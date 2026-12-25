import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';
import 'campus_issue_constants.dart';
import 'campus_issue_validator.dart';

/// Secure CampusFix complaint management endpoint with server-side RBAC,
/// ownership enforcement, input validation, and `complaint_status_history`.
class CampusIssueEndpoint extends Endpoint {
  /// Creates a new campus complaint owned by the authenticated caller.
  Future<CampusIssue> create(
    Session session,
    String title,
    String description,
    String category,
    String location,
  ) async {
    final userId = requireAuthUserId(session);
    final cleanTitle = CampusIssueValidator.requireValidTitle(title);
    final cleanDescription = CampusIssueValidator.requireValidDescription(
      description,
    );
    final cleanCategory = CampusIssueValidator.requireValidCategory(category);
    final cleanLocation = CampusIssueValidator.requireValidLocation(location);
    final now = DateTime.now().toUtc();
    final actorName = await _resolveDisplayName(
      session,
      userId,
      fallback: isSessionAdmin(session) ? 'Administrator' : 'Student',
    );

    return session.db.transaction((transaction) async {
      final issue = CampusIssue(
        title: cleanTitle,
        description: cleanDescription,
        category: cleanCategory,
        location: cleanLocation,
        status: CampusIssueConstants.statusPending,
        createdAt: now,
        updatedAt: now,
        studentId: userId,
      );

      final inserted = await CampusIssue.db.insertRow(
        session,
        issue,
        transaction: transaction,
      );

      await ComplaintStatusHistory.db.insertRow(
        session,
        ComplaintStatusHistory(
          issueId: inserted.id!,
          previousStatus: null,
          newStatus: CampusIssueConstants.statusPending,
          updatedBy: userId,
          updatedByName: actorName,
          remarks: 'Complaint submitted.',
          changedAt: now,
        ),
        transaction: transaction,
      );

      return inserted;
    });
  }

  /// Preserved `list` signature: Admins see all complaints; Students see only
  /// their own complaints. Results are ordered newest-first.
  Future<List<CampusIssue>> list(Session session) async {
    final userId = requireAuthUserId(session);
    if (isSessionAdmin(session)) {
      return CampusIssue.db.find(
        session,
        where: (t) => t.deletedAt.equals(null),
        orderBy: (t) => t.createdAt.desc(),
      );
    }

    return CampusIssue.db.find(
      session,
      where: (t) => t.studentId.equals(userId) & t.deletedAt.equals(null),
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
    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(category);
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
        Expression expr = t.studentId.equals(userId) & t.deletedAt.equals(null);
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
    requireAdminUserId(session);
    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(category);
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
        Expression expr = t.deletedAt.equals(null);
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

  /// Admin-only paginated listing returning safe display names (no student
  /// emails or credentials) plus total matching count for server pagination.
  Future<AdminIssuePage> listAllDetailed(
    Session session, {
    String? status,
    String? category,
    String? location,
    String? query,
    bool onlyUnassigned = false,
    bool onlyAssigned = false,
    bool openOnly = false,
    UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
    int offset = 0,
  }) async {
    requireAdminUserId(session);
    final validStatus = CampusIssueValidator.optionalValidStatus(status);
    final validCategory = CampusIssueValidator.optionalValidCategory(category);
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
      Expression expr = t.deletedAt.equals(null);
      if (validStatus != null) {
        expr = expr & t.status.equals(validStatus);
      }
      if (validCategory != null) {
        expr = expr & t.category.equals(validCategory);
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
      orderBy: (t) => t.createdAt.desc(),
      limit: safeLimit,
      offset: safeOffset,
    );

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
  /// Admins can access any complaint. Students can only access complaints they
  /// own (`studentId == authUserId`).
  Future<CampusIssueDetail> getDetail(Session session, int id) async {
    final userId = requireAuthUserId(session);
    final issue = await CampusIssue.db.findById(session, id);
    if (issue == null ||
        (issue.deletedAt != null && !isSessionAdmin(session))) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Complaint #$id was not found.',
      );
    }

    if (!isSessionAdmin(session) && issue.studentId != userId) {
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

    return CampusIssueDetail(
      issue: issue,
      history: history,
      studentName: studentName,
      assignedAdminName: assignedAdminName,
    );
  }

  /// Admin-only assignment of a complaint to an administrator (or null to
  /// unassign). Records an entry in `complaint_status_history`.
  Future<CampusIssue> assign(
    Session session,
    int id,
    UuidValue? adminId,
  ) async {
    final actorId = requireAdminUserId(session);
    final actorName = await _resolveDisplayName(session, actorId);

    String? targetAdminName;
    if (adminId != null) {
      final AuthUserModel targetUser;
      try {
        targetUser = await AuthServices.instance.authUsers.get(
          session,
          authUserId: adminId,
        );
      } on AuthUserNotFoundException {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Assigned administrator account was not found.',
        );
      }

      final assignedRole = resolveRoleFromScopes(targetUser.scopes);
      if (assignedRole != CampusFixRoles.admin &&
          assignedRole != CampusFixRoles.superAdmin) {
        throw CampusIssueException(
          code: 'validation_error',
          message: 'Complaints can only be assigned to ADMIN accounts.',
        );
      }
      targetAdminName = await _resolveDisplayName(session, adminId);
    }

    final now = DateTime.now().toUtc();
    return session.db.transaction((transaction) async {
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
          assignedAdminId: adminId,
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
  }

  /// Admin-only status update enforcing allowed transitions and recording a
  /// `complaint_status_history` audit row.
  Future<CampusIssue> updateStatus(
    Session session,
    int id,
    String newStatus, {
    String? remarks,
  }) async {
    final actorId = requireAdminUserId(session);
    final targetStatus = CampusIssueValidator.requireValidStatus(newStatus);
    final cleanRemarks = targetStatus == CampusIssueConstants.statusResolved
        ? CampusIssueValidator.requireValidRemarks(remarks ?? '')
        : CampusIssueValidator.optionalValidRemarks(remarks);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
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
  }

  /// Admin-only endpoint to append resolution remarks without changing status.
  Future<CampusIssue> addRemark(
    Session session,
    int id,
    String remark,
  ) async {
    final actorId = requireAdminUserId(session);
    final cleanRemark = CampusIssueValidator.requireValidRemarks(remark);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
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
  }

  /// Admin-only soft delete preserving the complaint row and all
  /// `complaint_status_history` audit records intact.
  Future<CampusIssue> softDelete(
    Session session,
    int id, {
    String? reason,
  }) async {
    final actorId = requireAdminUserId(session);
    final cleanReason = CampusIssueValidator.optionalValidRemarks(reason);
    final actorName = await _resolveDisplayName(session, actorId);
    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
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
  }

  /// Admin-only aggregate statistics across all active (non-deleted) complaints.
  Future<CampusIssueStats> getStats(Session session) async {
    requireAdminUserId(session);
    final issues = await CampusIssue.db.find(
      session,
      where: (t) => t.deletedAt.equals(null),
    );
    final recentActivity = await ComplaintStatusHistory.db.find(
      session,
      orderBy: (t) => t.changedAt.desc(),
      limit: 10,
    );

    final nowUtc = DateTime.now().toUtc();
    final todayStartUtc = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);

    var pending = 0;
    var inProgress = 0;
    var resolved = 0;
    var unassigned = 0;
    var submittedToday = 0;
    double totalResolutionHours = 0;
    var resolutionSamples = 0;

    final byCategory = <String, int>{
      for (final category in CampusIssueConstants.allowedCategories)
        category: 0,
    };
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
