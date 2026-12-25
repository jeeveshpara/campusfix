import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_auth.dart';
import '../generated/protocol.dart';
import '../notifications/notification_dispatch_service.dart';
import '../organizations/tenant_service.dart';

/// Shared M8 operations helper: department routing, SLA calculations, overdue
/// SLA scanning/escalation, and immutable governance audit logging.
abstract final class CampusFixOpsService {
  static const List<
    ({String code, String name, String description, String categories})
  >
  _defaultDepartments = [
    (
      code: 'IT_NETWORK',
      name: 'IT / Network',
      description: 'Campus Wi-Fi, network switches, and classroom AV systems.',
      categories: 'Wi-Fi',
    ),
    (
      code: 'ELECTRICAL',
      name: 'Electrical',
      description: 'Power supply, lighting, fans, and electrical panels.',
      categories: 'Electricity',
    ),
    (
      code: 'HOUSEKEEPING',
      name: 'Housekeeping',
      description: 'Sanitation, waste disposal, and custodial upkeep.',
      categories: 'Cleanliness',
    ),
    (
      code: 'CIVIL_MAINTENANCE',
      name: 'Civil Maintenance',
      description: 'Classroom furniture, plumbing, and water supply.',
      categories: 'Classroom,Water',
    ),
    (
      code: 'OPERATIONS',
      name: 'Operations Triage',
      description: 'General campus issues awaiting specialized triage.',
      categories: 'Other',
    ),
  ];

  /// Ensures the 5 standard campus departments and baseline SLA policies exist
  /// for [organizationId] (defaulting to the platform's main campus).
  static Future<void> ensureDefaults(
    Session session, {
    int? organizationId,
  }) async {
    final orgId =
        organizationId ??
        (await TenantService.ensureDefaultOrganization(session)).id!;
    final now = DateTime.now().toUtc();
    final existingDepts = await CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final existingCodes = existingDepts.map((d) => d.code).toSet();

    for (final spec in _defaultDepartments) {
      if (!existingCodes.contains(spec.code)) {
        await CampusDepartment.db.insertRow(
          session,
          CampusDepartment(
            organizationId: orgId,
            code: spec.code,
            name: spec.name,
            description: spec.description,
            defaultCategories: spec.categories,
            isActive: true,
            createdAt: now,
          ),
        );
      }
    }

    final existingPolicies = await SlaPolicy.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    if (existingPolicies.isEmpty) {
      for (final category in [
        'Wi-Fi',
        'Electricity',
        'Classroom',
        'Water',
        'Cleanliness',
        'Other',
      ]) {
        for (final priority in ['Low', 'Medium', 'High', 'Urgent']) {
          final defaults = defaultSlaMinutes(category, priority);
          await SlaPolicy.db.insertRow(
            session,
            SlaPolicy(
              organizationId: orgId,
              category: category,
              priority: priority,
              firstResponseMinutes: defaults.firstResponseMinutes,
              resolutionMinutes: defaults.resolutionMinutes,
              escalateUnassignedMinutes: defaults.escalateUnassignedMinutes,
              updatedAt: now,
            ),
          );
        }
      }
    }
  }

  /// Computes default SLA windows (in minutes) by category and priority.
  static ({
    int firstResponseMinutes,
    int resolutionMinutes,
    int escalateUnassignedMinutes,
  })
  defaultSlaMinutes(String category, String priority) {
    final (baseResp, baseRes) = switch (category) {
      'Electricity' || 'Water' => (240, 1440), // 4h response, 24h resolution
      'Wi-Fi' || 'Cleanliness' => (360, 1440), // 6h response, 24h resolution
      'Classroom' => (480, 2880), // 8h response, 48h resolution
      _ => (720, 4320), // 12h response, 72h resolution
    };
    final factor = switch (priority) {
      'Urgent' => 0.25,
      'High' => 0.5,
      'Low' => 2.0,
      _ => 1.0,
    };
    final firstResponse = (baseResp * factor).round().clamp(30, 4320);
    final resolution = (baseRes * factor).round().clamp(120, 14400);
    final escalateUnassigned = (firstResponse * 0.75).round().clamp(20, 2880);
    return (
      firstResponseMinutes: firstResponse,
      resolutionMinutes: resolution,
      escalateUnassignedMinutes: escalateUnassigned,
    );
  }

  /// Resolves the matching active [CampusDepartment] for [category] within
  /// [organizationId].
  static Future<CampusDepartment?> resolveDepartmentForCategory(
    Session session,
    String category, {
    int? organizationId,
  }) async {
    final orgId =
        organizationId ??
        (await TenantService.ensureDefaultOrganization(session)).id!;
    await ensureDefaults(session, organizationId: orgId);
    final departments = await CampusDepartment.db.find(
      session,
      where: (t) => t.isActive.equals(true) & t.organizationId.equals(orgId),
    );
    final target = category.trim().toLowerCase();
    for (final dept in departments) {
      final cats = dept.defaultCategories
          .split(',')
          .map((c) => c.trim().toLowerCase())
          .where((c) => c.isNotEmpty);
      if (cats.contains(target)) {
        return dept;
      }
    }
    return departments.where((d) => d.code == 'OPERATIONS').firstOrNull ??
        departments.firstOrNull;
  }

  /// Computes SLA deadlines from `sla_policy` (or defaults) anchored at [now].
  static Future<
    ({
      DateTime responseDueAt,
      DateTime resolutionDueAt,
      int escalateUnassignedMinutes,
    })
  >
  computeSlaDeadlines(
    Session session, {
    required String category,
    required String priority,
    required DateTime now,
    int? organizationId,
  }) async {
    final orgId =
        organizationId ??
        (await TenantService.ensureDefaultOrganization(session)).id!;
    await ensureDefaults(session, organizationId: orgId);
    final policy = await SlaPolicy.db.findFirstRow(
      session,
      where: (t) =>
          t.organizationId.equals(orgId) &
          t.category.equals(category) &
          t.priority.equals(priority),
    );
    final metrics = policy != null
        ? (
            firstResponseMinutes: policy.firstResponseMinutes,
            resolutionMinutes: policy.resolutionMinutes,
            escalateUnassignedMinutes: policy.escalateUnassignedMinutes,
          )
        : defaultSlaMinutes(category, priority);
    return (
      responseDueAt: now.add(Duration(minutes: metrics.firstResponseMinutes)),
      resolutionDueAt: now.add(Duration(minutes: metrics.resolutionMinutes)),
      escalateUnassignedMinutes: metrics.escalateUnassignedMinutes,
    );
  }

  /// Scans open complaints for SLA breaches or overdue unassigned escalations
  /// and appends system audit entries to `complaint_status_history`.
  static Future<int> scanAndEscalateOverdueIssues(
    Session session, {
    int? organizationId,
    DateTime? nowOverride,
  }) async {
    await TenantService.ensureDefaultOrganization(session);
    if (organizationId != null) {
      await ensureDefaults(session, organizationId: organizationId);
    } else {
      final activeOrgs = await Organization.db.find(
        session,
        where: (t) => t.isActive.equals(true),
      );
      for (final org in activeOrgs) {
        if (org.id != null) {
          await ensureDefaults(session, organizationId: org.id!);
        }
      }
    }

    final activeOrgIds = organizationId != null
        ? {organizationId}
        : (await Organization.db.find(
            session,
            where: (t) => t.isActive.equals(true),
          )).map((o) => o.id).whereType<int>().toSet();

    final now = (nowOverride ?? DateTime.now()).toUtc();
    final openIssues = await CampusIssue.db.find(
      session,
      where: (t) => organizationId != null
          ? t.organizationId.equals(organizationId) &
                t.deletedAt.equals(null) &
                t.status.notEquals('Resolved')
          : t.deletedAt.equals(null) & t.status.notEquals('Resolved'),
    );

    final policies = organizationId != null
        ? await SlaPolicy.db.find(
            session,
            where: (t) => t.organizationId.equals(organizationId),
          )
        : await SlaPolicy.db.find(session);
    final escalateWindowByKey = <String, int>{
      for (final p in policies)
        '${p.organizationId ?? 0}|${p.category}|${p.priority}':
            p.escalateUnassignedMinutes,
    };

    var updatedCount = 0;
    for (final issue in openIssues) {
      final issueId = issue.id;
      if (issueId == null) continue;
      if (issue.organizationId != null &&
          !activeOrgIds.contains(issue.organizationId)) {
        continue;
      }
      final priority = issue.priority ?? 'Medium';
      final responseBreached =
          issue.firstResponseAt == null &&
          issue.responseDueAt != null &&
          now.isAfter(issue.responseDueAt!);
      final resolutionBreached =
          issue.resolutionDueAt != null && now.isAfter(issue.resolutionDueAt!);
      final unassignedMinutes =
          escalateWindowByKey['${issue.organizationId ?? 0}|${issue.category}|$priority'] ??
          defaultSlaMinutes(issue.category, priority).escalateUnassignedMinutes;
      final unassignedEscalationDue =
          issue.assignedAdminId == null &&
          issue.escalatedAt == null &&
          now.isAfter(
            issue.createdAt.toUtc().add(Duration(minutes: unassignedMinutes)),
          );

      final shouldMarkBreached =
          (responseBreached || resolutionBreached) && issue.slaBreached != true;
      final shouldEscalate =
          (shouldMarkBreached || unassignedEscalationDue) &&
          issue.escalatedAt == null;

      if (!shouldMarkBreached && !shouldEscalate) continue;

      final nextPriority = shouldEscalate
          ? switch (priority) {
              'Low' => 'Medium',
              'Medium' => 'High',
              'High' => 'Urgent',
              _ => priority,
            }
          : priority;

      final reasons = <String>[
        if (resolutionBreached) 'Resolution SLA exceeded',
        if (responseBreached) 'First-response SLA exceeded',
        if (unassignedEscalationDue) 'Unassigned complaint auto-escalated',
      ];
      final historyRemark = shouldEscalate
          ? '${reasons.join('; ')}. Priority: $nextPriority.'
          : '${reasons.join('; ')}. Priority remains $nextPriority.';

      final updatedIssue = await session.db.transaction((transaction) async {
        final saved = await CampusIssue.db.updateRow(
          session,
          issue.copyWith(
            slaBreached:
                (issue.slaBreached ?? false) ||
                responseBreached ||
                resolutionBreached,
            escalatedAt: issue.escalatedAt ?? (shouldEscalate ? now : null),
            priority: nextPriority,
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
            updatedBy: null,
            updatedByName: 'CampusFix SLA Monitor',
            remarks: historyRemark,
            changedAt: now,
          ),
          transaction: transaction,
        );
        return saved;
      });
      await NotificationDispatchService.notifyIssueChange(
        session,
        eventType: shouldEscalate ? 'ESCALATED' : 'SLA_BREACHED',
        issue: updatedIssue,
        summary: shouldEscalate
            ? 'SLA Monitor escalated Complaint #$issueId (${reasons.join('; ')})'
            : 'SLA breach recorded on Complaint #$issueId (${reasons.join('; ')})',
        actorDisplayName: 'CampusFix SLA Monitor',
      );
      updatedCount++;
    }
    return updatedCount;
  }

  /// Resolves a safe display name for governance audit logs (never exposes
  /// sensitive credentials).
  static Future<String> resolveAuditDisplayName(
    Session session,
    UuidValue userId,
  ) async {
    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, userId);
    final fullName = profile?.fullName?.trim();
    if (fullName != null && fullName.isNotEmpty) return fullName;
    final email = profile?.email?.trim();
    if (email != null && email.isNotEmpty) return email;
    return userId.toString();
  }

  /// Inserts an immutable row into `role_audit_log`.
  static Future<void> recordGovernanceAudit(
    Session session, {
    required UuidValue actorUserId,
    required UuidValue targetUserId,
    required String action,
    String? previousValue,
    String? newValue,
    String? reason,
    int? organizationId,
  }) async {
    final orgId =
        organizationId ??
        (await TenantService.requireCallerMembership(
          session,
          targetUserId,
        )).organization.id;
    final actorName = await resolveAuditDisplayName(session, actorUserId);
    final targetName = await resolveAuditDisplayName(session, targetUserId);
    await RoleAuditLog.db.insertRow(
      session,
      RoleAuditLog(
        organizationId: orgId,
        actorUserId: actorUserId,
        actorDisplayName: actorName,
        targetUserId: targetUserId,
        targetDisplayName: targetName,
        action: action,
        previousValue: previousValue,
        newValue: newValue,
        reason: reason?.trim().isEmpty ?? true ? null : reason?.trim(),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Returns `true` when [userId] is a Technician assigned to [departmentId]
  /// or directly assigned to [issue].
  static Future<bool> canTechnicianAccessIssue(
    Session session,
    UuidValue userId,
    CampusIssue issue,
  ) async {
    if (!isSessionTechnician(session)) return isSessionAdmin(session);
    if (issue.assignedAdminId == userId) return true;
    final meta = await CampusUserMetadata.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    return meta?.departmentId != null &&
        meta!.departmentId == issue.departmentId;
  }
}
