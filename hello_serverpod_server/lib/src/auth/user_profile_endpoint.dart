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

  /// Lists all users holding the `ADMIN` role (admin-only).
  Future<List<CampusUserProfile>> listAdmins(Session session) async {
    requireAdminUserId(session);
    final users = await AuthServices.instance.authUsers.list(session);
    final admins = <CampusUserProfile>[];

    for (final user in users) {
      if (resolveRoleFromScopes(user.scopes) == CampusFixRoles.admin) {
        final profile = await AuthServices.instance.userProfiles
            .maybeFindUserProfileByUserId(session, user.id);
        admins.add(
          CampusUserProfile(
            authUserId: user.id,
            fullName: profile?.fullName,
            email: profile?.email,
            role: CampusFixRoles.admin,
            createdAt: user.createdAt,
            isBlocked: user.blocked,
          ),
        );
      }
    }

    return admins;
  }

  /// Promotes or demotes a user's role (admin-only).
  ///
  /// Revokes existing tokens for the target user so role changes apply
  /// immediately on subsequent requests.
  Future<CampusUserProfile> setUserRole(
    Session session,
    UuidValue targetAuthUserId,
    String role,
  ) async {
    requireAdminUserId(session);
    final normalizedRole = role.trim().toUpperCase();
    if (normalizedRole != CampusFixRoles.student &&
        normalizedRole != CampusFixRoles.admin) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Invalid role. Allowed values: STUDENT, ADMIN.',
      );
    }

    final scopes = normalizedRole == CampusFixRoles.admin
        ? {CampusFixScopes.student, CampusFixScopes.admin}
        : {CampusFixScopes.student};

    try {
      await AuthServices.instance.authUsers.update(
        session,
        authUserId: targetAuthUserId,
        scopes: scopes,
      );
    } on AuthUserNotFoundException {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target user account was not found.',
      );
    }

    await AuthServices.instance.tokenManager.revokeAllTokens(
      session,
      authUserId: targetAuthUserId,
    );

    return _buildProfile(session, targetAuthUserId);
  }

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
