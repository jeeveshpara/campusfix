import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../campus_issues/campus_fix_ops_service.dart';
import '../campus_issues/campus_issue_validator.dart';
import '../generated/protocol.dart';
import '../organizations/tenant_service.dart';
import 'campus_fix_auth.dart';

/// Authenticated profile and server-authoritative role management endpoint.
class UserProfileEndpoint extends Endpoint {
  /// Returns the caller's profile and authoritative role, enforcing `!blocked`.
  Future<CampusUserProfile> me(Session session) async {
    final authUserId = requireAuthUserId(session);
    await ensureUserNotBlocked(session, authUserId);
    return _buildProfile(session, authUserId);
  }

  /// Returns the server-authoritative DB role (`STUDENT`, `TECHNICIAN`,
  /// `ADMIN`, or `SUPER_ADMIN`).
  Future<String> verifyRole(Session session) async {
    final authUserId = requireAuthUserId(session);
    final AuthUserModel authUser;
    try {
      authUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: authUserId,
      );
    } on AuthUserNotFoundException {
      throw CampusIssueException(
        code: 'unauthorized',
        message: 'Authenticated user account was not found.',
      );
    }
    if (authUser.blocked) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Your account has been suspended.',
      );
    }
    return resolveRoleFromScopes(authUser.scopes);
  }

  /// Updates the caller's own full name in `serverpod_auth_core`.
  Future<CampusUserProfile> updateFullName(
    Session session,
    String fullName,
  ) async {
    final authUserId = requireAuthUserId(session);
    final cleanedName = CampusIssueValidator.requireValidFullName(fullName);

    await AuthServices.instance.userProfiles.changeFullName(
      session,
      authUserId,
      cleanedName,
    );

    return _buildProfile(session, authUserId);
  }

  /// Lists all users holding `ADMIN` or `SUPER_ADMIN` roles (admin-only).
  Future<List<CampusUserProfile>> listAdmins(Session session) async {
    final actorId = requireAdminUserId(session);
    final org = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;
    return _listUsersWithRoleFilter(
      session,
      organization: org,
      allowedRoles: const {CampusFixRoles.admin, CampusFixRoles.superAdmin},
    );
  }

  /// Lists all operations staff eligible for complaint assignment
  /// (`SUPER_ADMIN`, `ADMIN`, and `TECHNICIAN`).
  Future<List<CampusUserProfile>> listAssignableStaff(Session session) async {
    final actorId = requireStaffUserId(session);
    final org = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;
    return _listUsersWithRoleFilter(
      session,
      organization: org,
      allowedRoles: const {
        CampusFixRoles.superAdmin,
        CampusFixRoles.admin,
        CampusFixRoles.technician,
      },
    );
  }

  /// Lists all registered CampusFix users in the caller's campus workspace
  /// (students, technicians, admins, and superadmins) with optional role and
  /// search filtering (admin-only).
  Future<List<CampusUserProfile>> listUsers(
    Session session, {
    String? role,
    String? query,
  }) async {
    final actorId = requireAdminUserId(session);
    final org = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;

    final normalizedRole = role?.trim().toUpperCase();
    if (normalizedRole != null &&
        normalizedRole.isNotEmpty &&
        normalizedRole != CampusFixRoles.student &&
        normalizedRole != CampusFixRoles.technician &&
        normalizedRole != CampusFixRoles.admin &&
        normalizedRole != CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid role filter. Allowed values: STUDENT, TECHNICIAN, ADMIN, SUPER_ADMIN.',
      );
    }

    return _listUsersWithRoleFilter(
      session,
      organization: org,
      allowedRoles: normalizedRole != null && normalizedRole.isNotEmpty
          ? {normalizedRole}
          : null,
      query: query,
    );
  }

  /// Promotes or demotes a user's role across `STUDENT`, `TECHNICIAN`, `ADMIN`,
  /// and `SUPER_ADMIN`. Records an immutable [RoleAuditLog] entry and revokes
  /// existing sessions immediately.
  Future<CampusUserProfile> setUserRole(
    Session session,
    UuidValue targetAuthUserId,
    String role, {
    String? reason,
  }) async {
    final actorId = requireAdminUserId(session);
    final isActorSuperAdmin = isSessionSuperAdmin(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;
    final targetMembership = await TenantService.resolveTargetUserMembership(
      session,
      targetAuthUserId,
    );
    if (targetMembership.organization.id != callerOrg.id) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'You can only manage roles within your own campus workspace.',
      );
    }
    final normalizedRole = role.trim().toUpperCase();
    if (normalizedRole != CampusFixRoles.student &&
        normalizedRole != CampusFixRoles.technician &&
        normalizedRole != CampusFixRoles.admin &&
        normalizedRole != CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid role. Allowed values: STUDENT, TECHNICIAN, ADMIN, SUPER_ADMIN.',
      );
    }

    final targetUser = targetMembership.authUser;

    final currentTargetRole = resolveRoleFromScopes(targetUser.scopes);
    if (targetAuthUserId == actorId && normalizedRole != currentTargetRole) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'You cannot change your own role from this panel.',
      );
    }

    if (!isActorSuperAdmin) {
      if (normalizedRole == CampusFixRoles.superAdmin) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'Only SuperAdmin can assign the SUPER_ADMIN role.',
        );
      }
      if (currentTargetRole == CampusFixRoles.superAdmin) {
        throw CampusIssueException(
          code: 'forbidden',
          message: 'Only SuperAdmin can modify a SuperAdmin account.',
        );
      }
    }

    if (currentTargetRole == CampusFixRoles.superAdmin &&
        normalizedRole != CampusFixRoles.superAdmin) {
      await _assertSuperAdminCanBeDemoted(session, targetAuthUserId);
    }

    final targetProfile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, targetAuthUserId);
    final targetEmail = targetProfile?.email?.trim().toLowerCase();
    final isDemotingFromAdmin =
        (currentTargetRole == CampusFixRoles.admin ||
            currentTargetRole == CampusFixRoles.superAdmin) &&
        normalizedRole != CampusFixRoles.admin &&
        normalizedRole != CampusFixRoles.superAdmin;
    if (isDemotingFromAdmin && targetEmail != null) {
      final serverAdmins = resolveAdminEmailAllowlist(session.serverpod);
      if (serverAdmins.contains(targetEmail)) {
        throw CampusIssueException(
          code: 'validation_error',
          message:
              'Remove this email from the server adminEmails allowlist before demoting.',
        );
      }
      final existingOrgAdmins = TenantService.parseStringList(
        callerOrg.adminEmailsJson,
      );
      if (existingOrgAdmins.any((e) => e.toLowerCase() == targetEmail)) {
        final nextOrgAdmins = existingOrgAdmins
            .where((e) => e.toLowerCase() != targetEmail)
            .toList();
        await Organization.db.updateRow(
          session,
          callerOrg.copyWith(
            adminEmailsJson: nextOrgAdmins.isEmpty
                ? null
                : jsonEncode(nextOrgAdmins),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
      }
    }

    final scopes = switch (normalizedRole) {
      CampusFixRoles.superAdmin => {
        CampusFixScopes.student,
        CampusFixScopes.admin,
        CampusFixScopes.superAdmin,
      },
      CampusFixRoles.admin => {
        CampusFixScopes.student,
        CampusFixScopes.admin,
      },
      CampusFixRoles.technician => {
        CampusFixScopes.student,
        CampusFixScopes.technician,
      },
      _ => {CampusFixScopes.student},
    };

    await AuthServices.instance.authUsers.update(
      session,
      authUserId: targetAuthUserId,
      scopes: scopes,
    );
    await TenantService.upsertMembership(
      session,
      organizationId: callerOrg.id!,
      authUserId: targetAuthUserId,
      role: normalizedRole,
    );

    await AuthServices.instance.tokenManager.revokeAllTokens(
      session,
      authUserId: targetAuthUserId,
    );
    await session.messages.authenticationRevoked(
      targetAuthUserId.toString(),
      RevokedAuthenticationUser(),
    );

    await CampusFixOpsService.recordGovernanceAudit(
      session,
      actorUserId: actorId,
      targetUserId: targetAuthUserId,
      action: 'ROLE_CHANGE',
      previousValue: currentTargetRole,
      newValue: normalizedRole,
      reason: reason,
    );

    return _buildProfile(session, targetAuthUserId);
  }

  /// Suspends (`blocked: true`) or restores (`blocked: false`) a user account
  /// and records an immutable governance audit entry.
  Future<CampusUserProfile> setUserBlocked(
    Session session,
    UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  }) async {
    final actorId = requireAdminUserId(session);
    final isActorSuperAdmin = isSessionSuperAdmin(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;
    final targetMembership = await TenantService.resolveTargetUserMembership(
      session,
      targetAuthUserId,
    );
    if (targetMembership.organization.id != callerOrg.id) {
      throw CampusIssueException(
        code: 'forbidden',
        message:
            'You can only suspend or unblock users within your own campus workspace.',
      );
    }

    if (targetAuthUserId == actorId && blocked) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'You cannot suspend your own account.',
      );
    }

    final targetUser = targetMembership.authUser;

    final targetRole = resolveRoleFromScopes(targetUser.scopes);
    if (!isActorSuperAdmin && targetRole == CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Only SuperAdmin can suspend or unblock a SuperAdmin account.',
      );
    }
    if (blocked && targetRole == CampusFixRoles.superAdmin) {
      await _assertSuperAdminCanBeDemoted(session, targetAuthUserId);
    }

    await AuthServices.instance.authUsers.update(
      session,
      authUserId: targetAuthUserId,
      blocked: blocked,
    );
    setBlockedUserCache(targetAuthUserId, blocked);

    if (blocked) {
      await AuthServices.instance.tokenManager.revokeAllTokens(
        session,
        authUserId: targetAuthUserId,
      );
      await session.messages.authenticationRevoked(
        targetAuthUserId.toString(),
        RevokedAuthenticationUser(),
      );
    }

    await CampusFixOpsService.recordGovernanceAudit(
      session,
      actorUserId: actorId,
      targetUserId: targetAuthUserId,
      action: blocked ? 'USER_BLOCKED' : 'USER_UNBLOCKED',
      previousValue: targetUser.blocked ? 'BLOCKED' : 'ACTIVE',
      newValue: blocked ? 'BLOCKED' : 'ACTIVE',
      reason: reason,
    );

    return _buildProfile(session, targetAuthUserId);
  }

  /// Assigns or clears a staff member's operational department and records an
  /// immutable governance audit entry.
  Future<CampusUserProfile> setUserDepartment(
    Session session,
    UuidValue targetAuthUserId,
    int? departmentId,
  ) async {
    final actorId = requireAdminUserId(session);
    final isActorSuperAdmin = isSessionSuperAdmin(session);
    final callerOrg = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization;
    final targetMembership = await TenantService.resolveTargetUserMembership(
      session,
      targetAuthUserId,
    );
    if (targetMembership.organization.id != callerOrg.id) {
      throw CampusIssueException(
        code: 'forbidden',
        message:
            'You can only assign departments within your own campus workspace.',
      );
    }

    final targetUser = targetMembership.authUser;

    final targetRole = resolveRoleFromScopes(targetUser.scopes);
    if (!isActorSuperAdmin && targetRole == CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Only SuperAdmin can modify a SuperAdmin account.',
      );
    }

    CampusDepartment? nextDepartment;
    if (departmentId != null) {
      nextDepartment = await CampusDepartment.db.findById(
        session,
        departmentId,
      );
      if (nextDepartment == null ||
          !nextDepartment.isActive ||
          nextDepartment.organizationId != callerOrg.id) {
        throw CampusIssueException(
          code: 'not_found',
          message: 'Selected department was not found.',
        );
      }
    }

    final now = DateTime.now().toUtc();
    final existingMeta = await CampusUserMetadata.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(targetAuthUserId),
    );
    String? previousDepartmentName;
    if (existingMeta?.departmentId != null) {
      previousDepartmentName = (await CampusDepartment.db.findById(
        session,
        existingMeta!.departmentId!,
      ))?.name;
    }

    if (existingMeta == null) {
      await CampusUserMetadata.db.insertRow(
        session,
        CampusUserMetadata(
          authUserId: targetAuthUserId,
          departmentId: departmentId,
          updatedAt: now,
        ),
      );
    } else {
      await CampusUserMetadata.db.updateRow(
        session,
        existingMeta.copyWith(departmentId: departmentId, updatedAt: now),
      );
    }

    if (targetMembership.member != null) {
      await OrganizationMember.db.updateRow(
        session,
        targetMembership.member!.copyWith(departmentId: departmentId),
        columns: (t) => [t.departmentId],
      );
    }

    await session.messages.authenticationRevoked(
      targetAuthUserId.toString(),
      RevokedAuthenticationUser(),
    );

    await CampusFixOpsService.recordGovernanceAudit(
      session,
      actorUserId: actorId,
      targetUserId: targetAuthUserId,
      action: 'DEPARTMENT_ASSIGNED',
      previousValue: previousDepartmentName ?? 'Unassigned',
      newValue: nextDepartment?.name ?? 'Unassigned',
    );

    return _buildProfile(session, targetAuthUserId);
  }

  /// Returns recent immutable governance audit entries (admin-only, scoped to
  /// the caller's active campus workspace).
  Future<List<RoleAuditLog>> listRoleAuditLogs(
    Session session, {
    int limit = 50,
    int offset = 0,
  }) async {
    final actorId = requireAdminUserId(session);
    final orgId = (await TenantService.requireCallerMembership(
      session,
      actorId,
    )).organization.id!;
    return RoleAuditLog.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.createdAt.desc(),
      limit: limit.clamp(1, 200),
      offset: offset < 0 ? 0 : offset,
    );
  }

  Future<void> _assertSuperAdminCanBeDemoted(
    Session session,
    UuidValue targetAuthUserId,
  ) async {
    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, targetAuthUserId);
    final targetEmail = profile?.email?.trim().toLowerCase();
    final pinnedSuperAdmins = resolveSuperAdminEmailAllowlist(
      session.serverpod,
    );
    if (targetEmail != null && pinnedSuperAdmins.contains(targetEmail)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'This account is configured in superAdminEmails and cannot be demoted or suspended from the panel.',
      );
    }

    final allUsers = await AuthServices.instance.authUsers.list(session);
    final activeSuperAdmins = allUsers
        .where(
          (u) =>
              !u.blocked &&
              resolveRoleFromScopes(u.scopes) == CampusFixRoles.superAdmin,
        )
        .length;
    if (activeSuperAdmins <= 1) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'At least one active SuperAdmin must remain in CampusFix.',
      );
    }
  }

  Future<List<CampusUserProfile>> _listUsersWithRoleFilter(
    Session session, {
    required Organization organization,
    Set<String>? allowedRoles,
    String? query,
  }) async {
    final orgId = organization.id!;
    final normalizedQuery = query?.trim().toLowerCase();
    final users = await AuthServices.instance.authUsers.list(session);
    final allMembers = await OrganizationMember.db.find(
      session,
      orderBy: (t) => t.joinedAt.asc(),
    );
    final orgByUser = <UuidValue, int>{
      for (final m in allMembers) m.authUserId: m.organizationId,
    };
    final defaultOrg = await TenantService.ensureDefaultOrganization(session);
    final metadataList = await CampusUserMetadata.db.find(session);
    final departments = await CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final deptNameById = <int, String>{
      for (final d in departments)
        if (d.id != null) d.id!: d.name,
    };
    final deptIdByUser = <UuidValue, int?>{
      for (final m in metadataList) m.authUserId: m.departmentId,
    };

    final profiles = <CampusUserProfile>[];
    for (final user in users) {
      final userOrgId = orgByUser[user.id] ?? defaultOrg.id!;
      if (userOrgId != orgId) continue;

      final userRole = resolveRoleFromScopes(user.scopes);
      if (allowedRoles != null && !allowedRoles.contains(userRole)) {
        continue;
      }

      final profile = await AuthServices.instance.userProfiles
          .maybeFindUserProfileByUserId(session, user.id);

      if (normalizedQuery != null && normalizedQuery.isNotEmpty) {
        final nameMatch =
            profile?.fullName?.toLowerCase().contains(normalizedQuery) ?? false;
        final emailMatch =
            profile?.email?.toLowerCase().contains(normalizedQuery) ?? false;
        if (!nameMatch && !emailMatch) continue;
      }

      final deptId = deptIdByUser[user.id];
      profiles.add(
        CampusUserProfile(
          authUserId: user.id,
          fullName: profile?.fullName,
          email: profile?.email,
          role: userRole,
          createdAt: user.createdAt,
          isBlocked: user.blocked,
          departmentId: deptId,
          departmentName: deptId != null ? deptNameById[deptId] : null,
          organizationId: orgId,
          organizationName: organization.name,
          organizationSlug: organization.slug,
        ),
      );
    }

    profiles.sort((a, b) {
      final rankCmp = _roleRank(a.role).compareTo(_roleRank(b.role));
      if (rankCmp != 0) return rankCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return profiles;
  }

  static int _roleRank(String role) => switch (role) {
    CampusFixRoles.superAdmin => 0,
    CampusFixRoles.admin => 1,
    CampusFixRoles.technician => 2,
    _ => 3,
  };

  Future<CampusUserProfile> _buildProfile(
    Session session,
    UuidValue authUserId,
  ) async {
    final AuthUserModel authUser;
    try {
      authUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: authUserId,
      );
    } on AuthUserNotFoundException {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Authenticated user account was not found.',
      );
    }

    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, authUserId);
    final meta = await CampusUserMetadata.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    final membership = await TenantService.requireCallerMembership(
      session,
      authUserId,
    );
    final department = meta?.departmentId != null
        ? await CampusDepartment.db.findById(session, meta!.departmentId!)
        : null;

    return CampusUserProfile(
      authUserId: authUser.id,
      fullName: profile?.fullName,
      email: profile?.email,
      role: resolveRoleFromScopes(authUser.scopes),
      createdAt: authUser.createdAt,
      isBlocked: authUser.blocked,
      departmentId: meta?.departmentId,
      departmentName: department?.name,
      organizationId: membership.organization.id,
      organizationName: membership.organization.name,
      organizationSlug: membership.organization.slug,
    );
  }
}
