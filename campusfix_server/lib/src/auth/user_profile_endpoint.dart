import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../campus_issues/campus_issue_validator.dart';
import '../generated/protocol.dart';
import 'campus_fix_auth.dart';

/// Authenticated profile and server-authoritative role management endpoint.
class UserProfileEndpoint extends Endpoint {
  /// Returns the currently authenticated user's profile and authoritative role.
  Future<CampusUserProfile> me(Session session) async {
    final authUserId = requireAuthUserId(session);
    return _buildProfile(session, authUserId);
  }

  /// Returns the server-authoritative role (`STUDENT` or `ADMIN`).
  Future<String> verifyRole(Session session) async {
    requireAuthUserId(session);
    return resolveRoleFromScopes(session.authenticated!.scopes);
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
    requireAdminUserId(session);
    final users = await AuthServices.instance.authUsers.list(session);
    final admins = <CampusUserProfile>[];

    for (final user in users) {
      final role = resolveRoleFromScopes(user.scopes);
      if (role == CampusFixRoles.admin || role == CampusFixRoles.superAdmin) {
        final profile = await AuthServices.instance.userProfiles
            .maybeFindUserProfileByUserId(session, user.id);
        admins.add(
          CampusUserProfile(
            authUserId: user.id,
            fullName: profile?.fullName,
            email: profile?.email,
            role: role,
            createdAt: user.createdAt,
            isBlocked: user.blocked,
          ),
        );
      }
    }

    admins.sort((a, b) {
      final rankCmp = _roleRank(a.role).compareTo(_roleRank(b.role));
      if (rankCmp != 0) return rankCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return admins;
  }

  /// Lists all registered CampusFix users (students, admins, and superadmins)
  /// with optional role and search filtering (admin-only).
  Future<List<CampusUserProfile>> listUsers(
    Session session, {
    String? role,
    String? query,
  }) async {
    requireAdminUserId(session);

    final normalizedRole = role?.trim().toUpperCase();
    if (normalizedRole != null &&
        normalizedRole.isNotEmpty &&
        normalizedRole != CampusFixRoles.student &&
        normalizedRole != CampusFixRoles.admin &&
        normalizedRole != CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Invalid role filter. Allowed values: STUDENT, ADMIN, SUPER_ADMIN.',
      );
    }

    final normalizedQuery = query?.trim().toLowerCase();
    final users = await AuthServices.instance.authUsers.list(session);
    final profiles = <CampusUserProfile>[];

    for (final user in users) {
      final userRole = resolveRoleFromScopes(user.scopes);
      if (normalizedRole != null &&
          normalizedRole.isNotEmpty &&
          userRole != normalizedRole) {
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

      profiles.add(
        CampusUserProfile(
          authUserId: user.id,
          fullName: profile?.fullName,
          email: profile?.email,
          role: userRole,
          createdAt: user.createdAt,
          isBlocked: user.blocked,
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

  /// Promotes or demotes a user's role across `STUDENT`, `ADMIN`, and
  /// `SUPER_ADMIN`.
  ///
  /// Regular `ADMIN` accounts may promote `STUDENT` users to `ADMIN` and
  /// demote other regular `ADMIN` users back to `STUDENT`, but cannot assign
  /// or modify `SUPER_ADMIN` accounts. `SUPER_ADMIN` accounts can transition
  /// other users across all roles (`STUDENT`, `ADMIN`, `SUPER_ADMIN`), subject
  /// to keeping at least one `SUPER_ADMIN` and respecting `superAdminEmails`.
  /// Revokes existing tokens and live auth sessions so role changes apply
  /// immediately.
  Future<CampusUserProfile> setUserRole(
    Session session,
    UuidValue targetAuthUserId,
    String role,
  ) async {
    final actorId = requireAdminUserId(session);
    final isActorSuperAdmin = isSessionSuperAdmin(session);
    final normalizedRole = role.trim().toUpperCase();
    if (normalizedRole != CampusFixRoles.student &&
        normalizedRole != CampusFixRoles.admin &&
        normalizedRole != CampusFixRoles.superAdmin) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Invalid role. Allowed values: STUDENT, ADMIN, SUPER_ADMIN.',
      );
    }

    final AuthUserModel targetUser;
    try {
      targetUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: targetAuthUserId,
      );
    } on AuthUserNotFoundException {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target user account was not found.',
      );
    }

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
              'This account is configured in superAdminEmails and cannot be demoted from the panel.',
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
          message: 'At least one SuperAdmin must remain in CampusFix.',
        );
      }
    }

    final scopes = normalizedRole == CampusFixRoles.superAdmin
        ? {
            CampusFixScopes.student,
            CampusFixScopes.admin,
            CampusFixScopes.superAdmin,
          }
        : normalizedRole == CampusFixRoles.admin
        ? {CampusFixScopes.student, CampusFixScopes.admin}
        : {CampusFixScopes.student};

    await AuthServices.instance.authUsers.update(
      session,
      authUserId: targetAuthUserId,
      scopes: scopes,
    );

    await AuthServices.instance.tokenManager.revokeAllTokens(
      session,
      authUserId: targetAuthUserId,
    );
    await session.messages.authenticationRevoked(
      targetAuthUserId.toString(),
      RevokedAuthenticationUser(),
    );

    return _buildProfile(session, targetAuthUserId);
  }

  static int _roleRank(String role) => switch (role) {
    CampusFixRoles.superAdmin => 0,
    CampusFixRoles.admin => 1,
    _ => 2,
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

    return CampusUserProfile(
      authUserId: authUser.id,
      fullName: profile?.fullName,
      email: profile?.email,
      role: resolveRoleFromScopes(authUser.scopes),
      createdAt: authUser.createdAt,
      isBlocked: authUser.blocked,
    );
  }
}
