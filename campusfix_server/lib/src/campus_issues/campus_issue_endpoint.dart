import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';
import '../notifications/notification_dispatch_service.dart';
import '../organizations/tenant_service.dart';
import 'campus_fix_ops_service.dart';
import 'campus_issue_constants.dart';
import 'campus_issue_validator.dart';

/// Secure CampusFix complaint management endpoint with server-side RBAC,
/// ownership enforcement, input validation, and `complaint_status_history`.
class CampusIssueEndpoint extends Endpoint {
  /// Creates a new campus complaint owned by the authenticated caller,
  /// automatically routing to a department and assigning SLA deadlines.
  Future<CampusIssue> create(
    Session session,
    String title,
    String description,
    String category,
    String location, {
    String? priority,
  }) async {
    final userId = requireAuthUserId(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization;
    final orgId = callerOrg.id!;
    final cleanTitle = CampusIssueValidator.requireValidTitle(title);
    final cleanDescription = CampusIssueValidator.requireValidDescription(
      description,
    );
    final cleanCategory = CampusIssueValidator.requireValidCategory(
      category,
      allowedCategories: TenantService.allowedCategoriesForOrg(callerOrg),
    );
    final cleanLocation = CampusIssueValidator.requireValidLocation(location);
    final cleanPriority =
        CampusIssueValidator.optionalValidPriority(priority) ??
        CampusIssueConstants.priorityMedium;
    final now = DateTime.now().toUtc();
    final actorName = await _resolveDisplayName(
      session,
      userId,
      fallback: isSessionAdmin(session) ? 'Administrator' : 'Student',
    );
    final department = await CampusFixOpsService.resolveDepartmentForCategory(
      session,
      cleanCategory,
      organizationId: orgId,
    );
    final sla = await CampusFixOpsService.computeSlaDeadlines(
      session,
      category: cleanCategory,
      priority: cleanPriority,
      now: now,
      organizationId: orgId,
    );

    final created = await session.db.transaction((transaction) async {
      final issue = CampusIssue(
        title: cleanTitle,
        description: cleanDescription,
        category: cleanCategory,
        location: cleanLocation,
        status: CampusIssueConstants.statusPending,
        createdAt: now,
        updatedAt: now,
        studentId: userId,
        priority: cleanPriority,
        departmentId: department?.id,
        responseDueAt: sla.responseDueAt,
        resolutionDueAt: sla.resolutionDueAt,
        slaBreached: false,
        upvoteCount: 0,
        organizationId: orgId,
      );

      final inserted = await CampusIssue.db.insertRow(
        session,
        issue,
        transaction: transaction,
      );

      final routeNote = department != null
          ? 'Complaint submitted. Auto-routed to ${department.name} ($cleanPriority priority).'
          : 'Complaint submitted.';
      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: inserted.id!,
          previousStatus: null,
          newStatus: CampusIssueConstants.statusPending,
          updatedBy: userId,
          updatedByName: actorName,
          remarks: routeNote,
          changedAt: now,
        ),
        transaction: transaction,
      );

      return inserted;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'CREATED',
      issue: created,
      summary: 'New complaint #${created.id}: ${created.title}',
      actorUserId: userId,
      actorDisplayName: actorName,
      sendExternalNotifications: false,
    );
    return created;
  }

  /// Returns up to 3 active open complaints with matching location or title
  /// keywords so students can upvote existing campus issues instead of filing
  /// duplicates.
  Future<List<SimilarIssueHint>> findSimilarIssues(
    Session session,
    String title,
    String location,
  ) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final cleanTitle = CampusIssueValidator.sanitizeQuery(title) ?? '';
    final cleanLocation = CampusIssueValidator.sanitizeQuery(location) ?? '';
    if (cleanTitle.length < 3 && cleanLocation.length < 2) {
      return const [];
    }

    final openIssues = await CampusIssue.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(callerOrgId) &
          t.deletedAt.equals(null) &
          t.status.notEquals(CampusIssueConstants.statusResolved),
      orderBy: (t) => t.createdAt.desc(),
      limit: 120,
    );

    final tokens = cleanTitle
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3)
        .toSet();
    final locNeedle = cleanLocation.toLowerCase();

    final scored = <({int score, CampusIssue issue})>[];
    for (final issue in openIssues) {
      var score = 0;
      final issueTitle = issue.title.toLowerCase();
      final issueLoc = issue.location.toLowerCase();
      if (locNeedle.isNotEmpty &&
          (issueLoc.contains(locNeedle) || locNeedle.contains(issueLoc))) {
        score += 3;
      }
      for (final token in tokens) {
        if (issueTitle.contains(token)) score += 2;
      }
      if (score >= 3 ||
          (tokens.isNotEmpty && score >= 2 && locNeedle.isEmpty)) {
        scored.add((score: score, issue: issue));
      }
    }

    scored.sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      if (scoreCmp != 0) return scoreCmp;
      final voteCmp = (b.issue.upvoteCount ?? 0).compareTo(
        a.issue.upvoteCount ?? 0,
      );
      if (voteCmp != 0) return voteCmp;
      return b.issue.createdAt.compareTo(a.issue.createdAt);
    });

    return scored
        .take(3)
        .map(
          (e) => SimilarIssueHint(
            issueId: e.issue.id!,
            title: e.issue.title,
            location: e.issue.location,
            status: e.issue.status,
            upvoteCount: e.issue.upvoteCount ?? 0,
            createdAt: e.issue.createdAt,
          ),
        )
        .toList();
  }

  /// Toggles an upvote ("Me Too") for an active complaint and updates the
  /// complaint's persisted `upvoteCount`.
  Future<CampusIssue> toggleUpvote(Session session, int issueId) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final now = DateTime.now().toUtc();

    final updated = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        issueId,
        transaction: transaction,
      );
      if (issue == null || issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$issueId was not found.',
        );
      }
      if (issue.organizationId != callerOrgId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You do not have access to this campus complaint.',
        );
      }

      final existing = await IssueUpvote.db.findFirstRow(
        session,
        where: (t) => t.issueId.equals(issueId) & t.userId.equals(userId),
        transaction: transaction,
      );

      if (existing != null) {
        await IssueUpvote.db.deleteRow(
          session,
          existing,
          transaction: transaction,
        );
      } else {
        await IssueUpvote.db.insertRow(
          session,
          IssueUpvote(issueId: issueId, userId: userId, createdAt: now),
          transaction: transaction,
        );
      }

      final totalUpvotes = await IssueUpvote.db.count(
        session,
        where: (t) => t.issueId.equals(issueId),
        transaction: transaction,
      );

      return CampusIssue.db.updateRow(
        session,
        issue.copyWith(upvoteCount: totalUpvotes, updatedAt: now),
        transaction: transaction,
      );
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'UPVOTED',
      issue: updated,
      summary:
          'Complaint #$issueId now has ${updated.upvoteCount ?? 0} upvote(s).',
      actorUserId: userId,
      sendExternalNotifications: false,
    );
    return updated;
  }

  /// Allows the owning student to submit a 1–5 star resolution satisfaction
  /// rating after a complaint has been resolved.
  Future<CampusIssue> submitSatisfactionRating(
    Session session,
    int issueId,
    int rating, {
    String? comment,
  }) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final cleanRating = CampusIssueValidator.requireValidSatisfactionRating(
      rating,
    );
    final cleanComment = CampusIssueValidator.optionalValidRemarks(comment);
    final now = DateTime.now().toUtc();
    final actorName = await _resolveDisplayName(
      session,
      userId,
      fallback: 'Student',
    );

    final rated = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        issueId,
        transaction: transaction,
      );
      if (issue == null || issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$issueId was not found.',
        );
      }
      if (issue.organizationId != callerOrgId || issue.studentId != userId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You can only rate resolution of your own complaints.',
        );
      }
      if (issue.status != CampusIssueConstants.statusResolved) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Only resolved complaints can be rated.',
        );
      }

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          satisfactionRating: cleanRating,
          feedbackComment: cleanComment,
          ratedAt: now,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: issueId,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: userId,
          updatedByName: actorName,
          remarks: cleanComment == null
              ? 'Student rated resolution $cleanRating/5 stars.'
              : 'Student rated resolution $cleanRating/5 stars: $cleanComment',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'RATED',
      issue: rated,
      summary: 'Complaint #$issueId rated $cleanRating/5 stars by $actorName.',
      actorUserId: userId,
      actorDisplayName: actorName,
      sendExternalNotifications: false,
    );
    return rated;
  }

  /// Allows the owning student to reopen a resolved complaint within the 7-day
  /// post-resolution window.
  Future<CampusIssue> reopenIssue(
    Session session,
    int issueId,
    String reason,
  ) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final cleanReason = CampusIssueValidator.requireValidRemarks(reason);
    final now = DateTime.now().toUtc();
    final actorName = await _resolveDisplayName(
      session,
      userId,
      fallback: 'Student',
    );

    final reopened = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        issueId,
        transaction: transaction,
      );
      if (issue == null || issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$issueId was not found.',
        );
      }
      if (issue.organizationId != callerOrgId || issue.studentId != userId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You can only reopen your own complaints.',
        );
      }
      if (issue.status != CampusIssueConstants.statusResolved) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Only resolved complaints can be reopened.',
        );
      }
      final resolvedAt = issue.resolvedAt?.toUtc();
      if (resolvedAt == null ||
          now.difference(resolvedAt) >
              CampusIssueConstants.studentReopenWindow) {
        throw CampusIssueException(
          code: 'validation_error',
          message:
              'The 7-day post-resolution reopen window has expired for Complaint #$issueId.',
        );
      }

      CampusIssueValidator.validateStatusTransition(
        currentStatus: issue.status,
        targetStatus: CampusIssueConstants.statusInProgress,
      );

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          status: CampusIssueConstants.statusInProgress,
          resolvedAt: null,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: issueId,
          previousStatus: issue.status,
          newStatus: CampusIssueConstants.statusInProgress,
          updatedBy: userId,
          updatedByName: actorName,
          remarks: 'Reopened by student: $cleanReason',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'REOPENED',
      issue: reopened,
      summary: 'Complaint #$issueId reopened by $actorName: $cleanReason',
      actorUserId: userId,
      actorDisplayName: actorName,
    );
    return reopened;
  }

  /// Preserved `list` signature: Admins see all complaints in their campus;
  /// Students see only their own complaints. Results are ordered newest-first.
  Future<List<CampusIssue>> list(Session session) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    if (isSessionAdmin(session)) {
      return CampusIssue.db.find(
        session,
        where: (t) =>
            t.organizationId.equals(callerOrgId) & t.deletedAt.equals(null),
        orderBy: (t) => t.createdAt.desc(),
      );
    }

    return CampusIssue.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(callerOrgId) &
          t.studentId.equals(userId) &
          t.deletedAt.equals(null),
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  /// Lists complaints owned by the authenticated student with optional filters.
  Future<List<CampusIssue>> listMyIssues(
    Session session, {
    String? status,
    String? category,
    String? location,
    String? query,
  }) async {
    final userId = requireAuthUserId(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization;
    final callerOrgId = callerOrg.id!;
    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(
      category,
      allowedCategories: TenantService.allowedCategoriesForOrg(callerOrg),
    );
    final cleanLocation = CampusIssueValidator.sanitizeQuery(location);
    final cleanQuery = CampusIssueValidator.sanitizeQuery(query);
    final escapedLocation = cleanLocation == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanLocation);
    final escapedQuery = cleanQuery == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanQuery);

    final issues = await CampusIssue.db.find(
      session,
      where: (t) {
        Expression expr =
            t.organizationId.equals(callerOrgId) &
            t.studentId.equals(userId) &
            t.deletedAt.equals(null);
        if (validStatus != null) {
          expr = expr & t.status.equals(validStatus);
        }
        if (validCategory != null) {
          expr = expr & t.category.equals(validCategory);
        }
        if (escapedLocation != null) {
          expr = expr & t.location.ilike('%$escapedLocation%');
        }
        if (escapedQuery != null) {
          final id = int.tryParse(cleanQuery!.replaceFirst(RegExp(r'^#'), ''));
          Expression matches =
              t.title.ilike('%$escapedQuery%') |
              t.description.ilike('%$escapedQuery%') |
              t.location.ilike('%$escapedQuery%');
          if (id != null && id > 0) matches = matches | t.id.equals(id);
          expr = expr & matches;
        }
        return expr;
      },
      orderBy: (t) => t.createdAt.desc(),
    );

    return issues;
  }

  /// Admin-only complaint listing with filtering and pagination.
  Future<List<CampusIssue>> listAll(
    Session session, {
    String? status,
    String? category,
    String? location,
    String? query,
    int limit = CampusIssueConstants.defaultListLimit,
    int offset = 0,
  }) async {
    final adminId = requireAdminUserId(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      adminId,
    )).organization;
    final callerOrgId = callerOrg.id!;
    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(
      category,
      allowedCategories: TenantService.allowedCategoriesForOrg(callerOrg),
    );
    final cleanLocation = CampusIssueValidator.sanitizeQuery(location);
    final cleanQuery = CampusIssueValidator.sanitizeQuery(query);
    final escapedLocation = cleanLocation == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanLocation);
    final escapedQuery = cleanQuery == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanQuery);
    final safeLimit = limit.clamp(1, CampusIssueConstants.maxListLimit);
    final safeOffset = offset < 0 ? 0 : offset;

    return CampusIssue.db.find(
      session,
      where: (t) {
        Expression expr =
            t.organizationId.equals(callerOrgId) & t.deletedAt.equals(null);
        if (validStatus != null) {
          expr = expr & t.status.equals(validStatus);
        }
        if (validCategory != null) {
          expr = expr & t.category.equals(validCategory);
        }
        if (escapedLocation != null) {
          expr = expr & t.location.ilike('%$escapedLocation%');
        }
        if (escapedQuery != null) {
          final id = int.tryParse(cleanQuery!.replaceFirst(RegExp(r'^#'), ''));
          Expression matches =
              t.title.ilike('%$escapedQuery%') |
              t.description.ilike('%$escapedQuery%') |
              t.location.ilike('%$escapedQuery%');
          if (id != null && id > 0) matches = matches | t.id.equals(id);
          expr = expr & matches;
        }
        return expr;
      },
      orderBy: (t) => t.createdAt.desc(),
      limit: safeLimit,
      offset: safeOffset,
    );
  }

  /// Operations paginated listing returning safe display names (no student
  /// emails or credentials) plus department labels and server pagination.
  /// Technicians automatically receive only issues assigned to them or queued
  /// in their assigned department.
  Future<AdminIssuePage> listAllDetailed(
    Session session, {
    String? status,
    String? category,
    String? location,
    String? query,
    String? priority,
    int? departmentId,
    bool onlyUnassigned = false,
    bool onlyAssigned = false,
    bool openOnly = false,
    bool? onlySlaBreached,
    UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    int limit = 20,
    int offset = 0,
  }) async {
    final staffId = requireStaffUserId(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      staffId,
    )).organization;
    final callerOrgId = callerOrg.id!;
    final isTechOnly = isSessionTechnician(session);
    int? techDeptId;
    if (isTechOnly) {
      final meta = await CampusUserMetadata.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(staffId),
      );
      techDeptId = meta?.departmentId;
    }

    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(
      category,
      allowedCategories: TenantService.allowedCategoriesForOrg(callerOrg),
    );
    final validPriority = CampusIssueValidator.optionalValidPriority(priority);
    final cleanLocation = CampusIssueValidator.sanitizeQuery(location);
    final cleanQuery = CampusIssueValidator.sanitizeQuery(query);
    final escapedLocation = cleanLocation == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanLocation);
    final escapedQuery = cleanQuery == null
        ? null
        : CampusIssueValidator.escapeLikePattern(cleanQuery);
    final safeLimit = limit.clamp(1, CampusIssueConstants.maxListLimit);
    final safeOffset = offset < 0 ? 0 : offset;

    Expression buildWhere(CampusIssueTable t) {
      Expression expr =
          t.organizationId.equals(callerOrgId) & t.deletedAt.equals(null);
      if (isTechOnly) {
        if (techDeptId != null) {
          expr =
              expr &
              (t.assignedAdminId.equals(staffId) |
                  t.departmentId.equals(techDeptId));
        } else {
          expr = expr & t.assignedAdminId.equals(staffId);
        }
      }
      if (validStatus != null) {
        expr = expr & t.status.equals(validStatus);
      }
      if (validCategory != null) {
        expr = expr & t.category.equals(validCategory);
      }
      if (validPriority != null) {
        expr = expr & t.priority.equals(validPriority);
      }
      if (departmentId != null) {
        expr = expr & t.departmentId.equals(departmentId);
      }
      if (onlySlaBreached == true) {
        expr = expr & t.slaBreached.equals(true);
      }
      if (escapedLocation != null) {
        expr = expr & t.location.ilike('%$escapedLocation%');
      }
      if (onlyUnassigned) {
        expr = expr & t.assignedAdminId.equals(null);
      } else if (onlyAssigned) {
        expr = expr & t.assignedAdminId.notEquals(null);
      } else if (assignedAdminId != null) {
        expr = expr & t.assignedAdminId.equals(assignedAdminId);
      }
      if (openOnly) {
        expr = expr & t.status.notEquals(CampusIssueConstants.statusResolved);
      }
      if (startDate != null) {
        expr = expr & (t.createdAt >= startDate.toUtc());
      }
      if (endDate != null) {
        expr = expr & (t.createdAt <= endDate.toUtc());
      }
      if (escapedQuery != null) {
        final id = int.tryParse(cleanQuery!.replaceFirst(RegExp(r'^#'), ''));
        Expression matches =
            t.title.ilike('%$escapedQuery%') |
            t.description.ilike('%$escapedQuery%') |
            t.location.ilike('%$escapedQuery%') |
            t.category.ilike('%$escapedQuery%');
        if (id != null && id > 0) matches = matches | t.id.equals(id);
        expr = expr & matches;
      }
      return expr;
    }

    final totalCount = await CampusIssue.db.count(
      session,
      where: buildWhere,
    );
    final issues = await CampusIssue.db.find(
      session,
      where: buildWhere,
      orderBy: switch (sortBy) {
        'most_upvoted' => (t) => t.upvoteCount.desc(),
        'sla_due' => (t) => t.resolutionDueAt.asc(),
        _ => (t) => t.createdAt.desc(),
      },
      limit: safeLimit,
      offset: safeOffset,
    );

    final departments = await CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(callerOrgId),
    );
    final deptNameById = <int, String>{
      for (final d in departments)
        if (d.id != null) d.id!: d.name,
    };

    final nameCache = <UuidValue, String?>{};
    Future<String?> cachedDisplayName(
      UuidValue? id, {
      required String fallback,
    }) async {
      if (id == null) return null;
      if (nameCache.containsKey(id)) return nameCache[id];
      final resolved = await _resolveDisplayName(
        session,
        id,
        fallback: fallback,
      );
      nameCache[id] = resolved;
      return resolved;
    }

    final rows = <AdminIssueRow>[];
    for (final issue in issues) {
      rows.add(
        AdminIssueRow(
          issue: issue,
          studentDisplayName: issue.studentId == null
              ? 'Legacy Report'
              : await cachedDisplayName(
                  issue.studentId,
                  fallback: 'Student',
                ),
          assignedAdminName: await cachedDisplayName(
            issue.assignedAdminId,
            fallback: 'Administrator',
          ),
          departmentName: issue.departmentId != null
              ? deptNameById[issue.departmentId!]
              : null,
        ),
      );
    }

    return AdminIssuePage(
      items: rows,
      totalCount: totalCount,
      limit: safeLimit,
      offset: safeOffset,
    );
  }

  /// Returns complaint details with status history.
  ///
  /// Admins/SuperAdmins can access any complaint. Technicians can access
  /// issues in their department or assigned to them. Students can access
  /// complaints they own (`studentId == authUserId`) or active public campus
  /// issues surfaced via duplicate/upvote workflows.
  Future<CampusIssueDetail> getDetail(Session session, int id) async {
    final userId = requireAuthUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      userId,
    )).organization.id!;
    final issue = await CampusIssue.db.findById(session, id);
    if (issue == null ||
        (issue.deletedAt != null && !isSessionAdmin(session))) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$id was not found.',
      );
    }
    if (issue.organizationId != callerOrgId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to view this complaint.',
      );
    }

    final isAdmin = isSessionAdmin(session);
    final canTech =
        isSessionTechnician(session) &&
        await CampusFixOpsService.canTechnicianAccessIssue(
          session,
          userId,
          issue,
        );
    if (!isAdmin && !canTech && issue.studentId != userId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have permission to view this complaint.',
      );
    }

    final history = await ComplaintStatusHistory.db.find(
      session,
      where: (t) => t.issueId.equals(id),
      orderBy: (t) => t.changedAt,
    );

    final studentName = issue.studentId != null
        ? await _resolveDisplayName(
            session,
            issue.studentId!,
            fallback: 'Student',
          )
        : null;
    final assignedAdminName = issue.assignedAdminId != null
        ? await _resolveDisplayName(
            session,
            issue.assignedAdminId!,
            fallback: 'Administrator',
          )
        : null;
    final department = issue.departmentId != null
        ? await CampusDepartment.db.findById(session, issue.departmentId!)
        : null;
    final upvote = await IssueUpvote.db.findFirstRow(
      session,
      where: (t) => t.issueId.equals(id) & t.userId.equals(userId),
    );
    final attachments = await IssueAttachment.db.find(
      session,
      where: (t) => t.issueId.equals(id),
      orderBy: (t) => t.createdAt,
    );

    return CampusIssueDetail(
      issue: issue,
      history: history,
      studentName: studentName,
      assignedAdminName: assignedAdminName,
      departmentName: department?.name,
      hasUserUpvoted: upvote != null,
      attachments: attachments,
    );
  }

  /// Admin-only assignment of a complaint to an administrator or technician
  /// (or null to unassign). Records `firstResponseAt` and an audit entry.
  Future<CampusIssue> assign(
    Session session,
    int id,
    UuidValue? adminId,
  ) async {
    final actorId = requireAdminUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    final actorName = await _resolveDisplayName(session, actorId);

    String? targetAdminName;
    if (adminId != null) {
      final targetMembership = await TenantService.resolveTargetUserMembership(
        session,
        adminId,
      );
      if (targetMembership.organization.id != callerOrgId) {
        throw CampusIssueException(
          code: 'forbidden',
          message:
              'Complaints can only be assigned to staff in the same campus.',
        );
      }
      final targetUser = targetMembership.authUser;
      if (targetUser.blocked) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Suspended staff accounts cannot be assigned complaints.',
        );
      }

      final assignedRole = resolveRoleFromScopes(targetUser.scopes);
      if (assignedRole != CampusFixRoles.admin &&
          assignedRole != CampusFixRoles.superAdmin &&
          assignedRole != CampusFixRoles.technician) {
        throw CampusIssueException(
          code: 'validation_error',
          message:
              'Complaints can only be assigned to ADMIN or TECHNICIAN accounts.',
        );
      }
      targetAdminName = await _resolveDisplayName(session, adminId);
    }

    final now = DateTime.now().toUtc();
    final assigned = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        id,
        transaction: transaction,
      );
      if (issue == null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$id was not found.',
        );
      }
      if (issue.organizationId != callerOrgId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You do not have access to this campus complaint.',
        );
      }
      if (issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaint #$id is archived and cannot be modified.',
        );
      }

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          assignedAdminId: adminId,
          firstResponseAt: issue.firstResponseAt ?? now,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      final remark = adminId == null
          ? 'Complaint unassigned.'
          : 'Assigned to ${targetAdminName ?? adminId.toString()}.';

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: id,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: actorId,
          updatedByName: actorName,
          remarks: remark,
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'ASSIGNED',
      issue: assigned,
      summary: adminId == null
          ? 'Complaint #$id unassigned by $actorName.'
          : 'Complaint #$id assigned to ${targetAdminName ?? 'staff'} by $actorName.',
      actorUserId: actorId,
      actorDisplayName: actorName,
    );
    return assigned;
  }

  /// Admin-only department reassignment.
  Future<CampusIssue> reassignDepartment(
    Session session,
    int id,
    int departmentId, {
    String? remarks,
  }) async {
    final actorId = requireAdminUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    final actorName = await _resolveDisplayName(session, actorId);
    final cleanRemarks = CampusIssueValidator.optionalValidRemarks(remarks);
    final department = await CampusDepartment.db.findById(
      session,
      departmentId,
    );
    if (department == null ||
        !department.isActive ||
        department.organizationId != callerOrgId) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target department was not found.',
      );
    }

    final now = DateTime.now().toUtc();
    final reassigned = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        id,
        transaction: transaction,
      );
      if (issue == null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$id was not found.',
        );
      }
      if (issue.organizationId != callerOrgId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You do not have access to this campus complaint.',
        );
      }
      if (issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaint #$id is archived and cannot be modified.',
        );
      }

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          departmentId: departmentId,
          firstResponseAt: issue.firstResponseAt ?? now,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: id,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: actorId,
          updatedByName: actorName,
          remarks: cleanRemarks ?? 'Routed to department ${department.name}.',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'DEPARTMENT_CHANGED',
      issue: reassigned,
      summary: 'Complaint #$id routed to ${department.name}.',
      actorUserId: actorId,
      actorDisplayName: actorName,
    );
    return reassigned;
  }

  /// Operations staff status update enforcing allowed transitions, technician
  /// department authorization, and `complaint_status_history` recording.
  Future<CampusIssue> updateStatus(
    Session session,
    int id,
    String newStatus, {
    String? remarks,
  }) async {
    final actorId = requireStaffUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    final targetStatus = CampusIssueValidator.requireValidStatus(newStatus);
    final cleanRemarks = targetStatus == CampusIssueConstants.statusResolved
        ? CampusIssueValidator.requireValidRemarks(remarks ?? '')
        : CampusIssueValidator.optionalValidRemarks(remarks);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    final existing = await CampusIssue.db.findById(session, id);
    if (existing == null) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$id was not found.',
      );
    }
    if (existing.organizationId != callerOrgId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have access to this campus complaint.',
      );
    }
    if (!await CampusFixOpsService.canTechnicianAccessIssue(
      session,
      actorId,
      existing,
    )) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You can only update complaints in your assigned department.',
      );
    }

    final updatedIssue = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        id,
        transaction: transaction,
      );
      if (issue == null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$id was not found.',
        );
      }
      if (issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaint #$id is archived and cannot be modified.',
        );
      }

      CampusIssueValidator.validateStatusTransition(
        currentStatus: issue.status,
        targetStatus: targetStatus,
      );

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          status: targetStatus,
          resolutionRemarks: cleanRemarks ?? issue.resolutionRemarks,
          firstResponseAt: issue.firstResponseAt ?? now,
          updatedAt: now,
          resolvedAt: targetStatus == CampusIssueConstants.statusResolved
              ? now
              : null,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: id,
          previousStatus: issue.status,
          newStatus: targetStatus,
          updatedBy: actorId,
          updatedByName: actorName,
          remarks: cleanRemarks,
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    final statusEventType = targetStatus == CampusIssueConstants.statusResolved
        ? 'RESOLVED'
        : 'UPDATED';
    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: statusEventType,
      issue: updatedIssue,
      summary: cleanRemarks != null
          ? 'Complaint #$id status changed to $targetStatus: $cleanRemarks'
          : 'Complaint #$id status changed to $targetStatus by $actorName.',
      actorUserId: actorId,
      actorDisplayName: actorName,
    );
    return updatedIssue;
  }

  /// Operations staff endpoint to append resolution remarks without changing
  /// status.
  Future<CampusIssue> addRemark(
    Session session,
    int id,
    String remark,
  ) async {
    final actorId = requireStaffUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    final cleanRemark = CampusIssueValidator.requireValidRemarks(remark);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    final existing = await CampusIssue.db.findById(session, id);
    if (existing == null) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$id was not found.',
      );
    }
    if (existing.organizationId != callerOrgId) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You do not have access to this campus complaint.',
      );
    }
    if (!await CampusFixOpsService.canTechnicianAccessIssue(
      session,
      actorId,
      existing,
    )) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You can only update complaints in your assigned department.',
      );
    }

    final remarked = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        id,
        transaction: transaction,
      );
      if (issue == null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$id was not found.',
        );
      }
      if (issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaint #$id is archived and cannot be modified.',
        );
      }

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          resolutionRemarks: cleanRemark,
          firstResponseAt: issue.firstResponseAt ?? now,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: id,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: actorId,
          updatedByName: actorName,
          remarks: cleanRemark,
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'REMARKED',
      issue: remarked,
      summary: 'New remark on Complaint #$id from $actorName: $cleanRemark',
      actorUserId: actorId,
      actorDisplayName: actorName,
    );
    return remarked;
  }

  /// Lists active operational departments in the caller's campus (staff-only).
  Future<List<CampusDepartment>> listDepartments(Session session) async {
    final staffId = requireStaffUserId(session);
    final orgId = (await TenantService.requireCallerMembership(
      session,
      staffId,
    )).organization.id!;
    await CampusFixOpsService.ensureDefaults(session, organizationId: orgId);
    return CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId) & t.isActive.equals(true),
      orderBy: (t) => t.name.asc(),
    );
  }

  /// Lists configured SLA policies in the caller's campus (admin-only).
  Future<List<SlaPolicy>> listSlaPolicies(Session session) async {
    final adminId = requireAdminUserId(session);
    final orgId = (await TenantService.requireCallerMembership(
      session,
      adminId,
    )).organization.id!;
    await CampusFixOpsService.ensureDefaults(session, organizationId: orgId);
    return SlaPolicy.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.category.asc(),
    );
  }

  /// Updates an SLA policy for a category + priority pair (admin-only).
  Future<SlaPolicy> upsertSlaPolicy(
    Session session, {
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  }) async {
    final adminId = requireAdminUserId(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      adminId,
    )).organization;
    final orgId = callerOrg.id!;
    final validCat = CampusIssueValidator.requireValidCategory(
      category,
      allowedCategories: TenantService.allowedCategoriesForOrg(callerOrg),
    );
    final validPrio = CampusIssueValidator.requireValidPriority(priority);
    const maxSlaMinutes = 525600; // 1 year cap prevents DateTime overflow.
    if (firstResponseMinutes < 15 ||
        resolutionMinutes < firstResponseMinutes ||
        escalateUnassignedMinutes < 10 ||
        firstResponseMinutes > maxSlaMinutes ||
        resolutionMinutes > maxSlaMinutes ||
        escalateUnassignedMinutes > maxSlaMinutes) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'SLA durations must be valid positive intervals up to 525,600 minutes.',
      );
    }

    final now = DateTime.now().toUtc();
    final existing = await SlaPolicy.db.findFirstRow(
      session,
      where: (t) =>
          t.organizationId.equals(orgId) &
          t.category.equals(validCat) &
          t.priority.equals(validPrio),
    );
    if (existing == null) {
      return SlaPolicy.db.insertRow(
        session,
        SlaPolicy(
          organizationId: orgId,
          category: validCat,
          priority: validPrio,
          firstResponseMinutes: firstResponseMinutes,
          resolutionMinutes: resolutionMinutes,
          escalateUnassignedMinutes: escalateUnassignedMinutes,
          updatedAt: now,
        ),
      );
    }
    return SlaPolicy.db.updateRow(
      session,
      existing.copyWith(
        firstResponseMinutes: firstResponseMinutes,
        resolutionMinutes: resolutionMinutes,
        escalateUnassignedMinutes: escalateUnassignedMinutes,
        updatedAt: now,
      ),
    );
  }

  /// Triggers an immediate SLA scan across open complaints in the caller's campus (admin-only).
  Future<int> runSlaScanNow(Session session) async {
    final adminId = requireAdminUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      adminId,
    )).organization.id!;
    return CampusFixOpsService.scanAndEscalateOverdueIssues(
      session,
      organizationId: callerOrgId,
    );
  }

  /// Admin-only soft delete preserving the complaint row and all
  /// `complaint_status_history` audit records intact.
  Future<CampusIssue> softDelete(
    Session session,
    int id, {
    String? reason,
  }) async {
    final actorId = requireAdminUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    final cleanReason = CampusIssueValidator.optionalValidRemarks(reason);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    final archived = await session.db.transaction((transaction) async {
      final issue = await CampusIssue.db.findById(
        session,
        id,
        transaction: transaction,
      );
      if (issue == null) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Complaint #$id was not found.',
        );
      }
      if (issue.organizationId != callerOrgId) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'You do not have access to this campus complaint.',
        );
      }
      if (issue.deletedAt != null) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaint #$id is already archived.',
        );
      }

      final updated = await CampusIssue.db.updateRow(
        session,
        issue.copyWith(
          deletedAt: now,
          deletedBy: actorId,
          updatedAt: now,
        ),
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: id,
          previousStatus: issue.status,
          newStatus: issue.status,
          updatedBy: actorId,
          updatedByName: actorName,
          remarks: cleanReason ?? 'Complaint soft-deleted (archived).',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return updated;
    });

    await NotificationDispatchService.notifyIssueChange(
      session,
      eventType: 'ARCHIVED',
      issue: archived,
      summary: 'Complaint #$id archived by $actorName.',
      actorUserId: actorId,
      actorDisplayName: actorName,
      sendExternalNotifications: false,
    );
    return archived;
  }

  /// Staff aggregate statistics across all active (non-deleted) complaints.
  Future<CampusIssueStats> getStats(Session session) async {
    final staffId = requireStaffUserId(session);
    final callerOrgId = (await TenantService.requireCallerMembership(
      session,
      staffId,
    )).organization.id!;
    final isTechOnly = isSessionTechnician(session);
    int? techDeptId;
    if (isTechOnly) {
      techDeptId = (await CampusUserMetadata.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(staffId),
      ))?.departmentId;
    }

    final issues = await CampusIssue.db.find(
      session,
      where: (t) {
        Expression expr =
            t.organizationId.equals(callerOrgId) & t.deletedAt.equals(null);
        if (isTechOnly) {
          expr = techDeptId != null
              ? expr &
                    (t.assignedAdminId.equals(staffId) |
                        t.departmentId.equals(techDeptId))
              : expr & t.assignedAdminId.equals(staffId);
        }
        return expr;
      },
    );
    final orgIssueIds = {
      for (final issue in issues)
        if (issue.id != null) issue.id!,
    };
    final recentActivity = orgIssueIds.isEmpty
        ? <ComplaintStatusHistory>[]
        : await ComplaintStatusHistory.db.find(
            session,
            where: (t) => t.issueId.inSet(orgIssueIds),
            orderBy: (t) => t.changedAt.desc(),
            limit: 10,
          );
    final departments = await CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(callerOrgId),
    );
    final deptNameById = <int, String>{
      for (final d in departments)
        if (d.id != null) d.id!: d.name,
    };

    final nowUtc = DateTime.now().toUtc();
    final todayStartUtc = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);

    var pending = 0;
    var inProgress = 0;
    var resolved = 0;
    var unassigned = 0;
    var submittedToday = 0;
    var slaBreached = 0;
    var escalated = 0;
    var urgent = 0;
    double totalResolutionHours = 0;
    var resolutionSamples = 0;
    var totalRating = 0;
    var ratingSamples = 0;

    final byCategory = <String, int>{
      for (final category in CampusIssueConstants.allowedCategories)
        category: 0,
    };
    final byPriority = <String, int>{
      for (final priority in CampusIssueConstants.allowedPriorities)
        priority: 0,
    };
    final byDepartment = <String, int>{};
    final byLocation = <String, int>{};

    // Pre-populate last 14 days trend with zeros for accurate time series.
    final dailyTrend = <String, int>{};
    for (var i = 13; i >= 0; i--) {
      final day = todayStartUtc.subtract(Duration(days: i));
      final key =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      dailyTrend[key] = 0;
    }

    for (final issue in issues) {
      switch (issue.status) {
        case CampusIssueConstants.statusResolved:
          resolved++;
        case CampusIssueConstants.statusInProgress:
          inProgress++;
        default:
          pending++;
      }

      if (issue.assignedAdminId == null) {
        unassigned++;
      }
      if (issue.slaBreached == true &&
          issue.status != CampusIssueConstants.statusResolved) {
        slaBreached++;
      }
      if (issue.escalatedAt != null) {
        escalated++;
      }
      final prio = issue.priority ?? CampusIssueConstants.priorityMedium;
      byPriority[prio] = (byPriority[prio] ?? 0) + 1;
      if (prio == CampusIssueConstants.priorityUrgent &&
          issue.status != CampusIssueConstants.statusResolved) {
        urgent++;
      }
      if (issue.departmentId != null) {
        final deptName =
            deptNameById[issue.departmentId!] ??
            'Department #${issue.departmentId}';
        byDepartment[deptName] = (byDepartment[deptName] ?? 0) + 1;
      }
      if (issue.satisfactionRating != null) {
        totalRating += issue.satisfactionRating!;
        ratingSamples++;
      }

      final createdUtc = issue.createdAt.toUtc();
      if (!createdUtc.isBefore(todayStartUtc)) {
        submittedToday++;
      }
      final dayKey =
          '${createdUtc.year}-${createdUtc.month.toString().padLeft(2, '0')}-${createdUtc.day.toString().padLeft(2, '0')}';
      if (dailyTrend.containsKey(dayKey)) {
        dailyTrend[dayKey] = dailyTrend[dayKey]! + 1;
      }

      if (issue.status == CampusIssueConstants.statusResolved &&
          issue.resolvedAt != null) {
        final diffMinutes = issue.resolvedAt!
            .toUtc()
            .difference(createdUtc)
            .inMinutes;
        if (diffMinutes >= 0) {
          totalResolutionHours += diffMinutes / 60.0;
          resolutionSamples++;
        }
      }

      byCategory[issue.category] = (byCategory[issue.category] ?? 0) + 1;
      final loc = issue.location.trim();
      if (loc.isNotEmpty) {
        byLocation[loc] = (byLocation[loc] ?? 0) + 1;
      }
    }

    final sortedLocations = byLocation.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return CampusIssueStats(
      total: issues.length,
      pending: pending,
      inProgress: inProgress,
      resolved: resolved,
      unassigned: unassigned,
      submittedToday: submittedToday,
      awaitingAttention: pending + inProgress,
      averageResolutionHours: resolutionSamples == 0
          ? null
          : totalResolutionHours / resolutionSamples,
      byCategory: byCategory,
      byLocation: {for (final entry in sortedLocations) entry.key: entry.value},
      dailyTrend: dailyTrend,
      recentActivity: recentActivity,
      slaBreached: slaBreached,
      escalated: escalated,
      urgent: urgent,
      byPriority: byPriority,
      byDepartment: byDepartment,
      averageSatisfactionRating: ratingSamples == 0
          ? null
          : totalRating / ratingSamples,
    );
  }

  Future<String> _resolveDisplayName(
    Session session,
    UuidValue authUserId, {
    String fallback = 'Administrator',
  }) async {
    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, authUserId);
    final fullName = profile?.fullName?.trim();
    if (fullName != null && fullName.isNotEmpty) return fullName;
    final userName = profile?.userName?.trim();
    if (userName != null && userName.isNotEmpty) return userName;
    // Never expose raw email addresses in audit logs, stats, or admin views.
    return fallback;
  }
}
