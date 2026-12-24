import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';

/// Serverpod scopes representing CampusFix RBAC roles.
abstract final class CampusFixScopes {
  static const Scope student = Scope('student');
  static const Scope admin = Scope('admin');
}

/// Public role labels returned to clients.
abstract final class CampusFixRoles {
  static const String student = 'STUDENT';
  static const String admin = 'ADMIN';
}

/// Parses an optional comma/semicolon/whitespace-separated admin email
/// allowlist from server configuration (e.g. `config/passwords.yaml`).
Set<String> parseAdminEmailAllowlist(String? rawAllowlist) {
  if (rawAllowlist == null || rawAllowlist.trim().isEmpty) {
    return const {};
  }
  return rawAllowlist
      .split(RegExp(r'[,;\s]+'))
      .map((email) => email.trim().toLowerCase())
      .where((email) => email.isNotEmpty)
      .toSet();
}

/// Resolves the authoritative role string from Serverpod [Scope]s.
String resolveRoleFromScopes(Iterable<Scope> scopes) {
  if (scopes.contains(CampusFixScopes.admin) || scopes.contains(Scope.admin)) {
    return CampusFixRoles.admin;
  }
  return CampusFixRoles.student;
}

/// Returns `true` when [session] holds an authenticated administrator scope.
bool isSessionAdmin(Session session) {
  final auth = session.authenticated;
  if (auth == null) return false;
  return auth.scopes.contains(CampusFixScopes.admin) ||
      auth.scopes.contains(Scope.admin);
}

/// Returns the authenticated user's [UuidValue] ID or throws unauthorized.
UuidValue requireAuthUserId(Session session) {
  final auth = session.authenticated;
  if (auth == null) {
    throw CampusIssueException(
      code: 'unauthorized',
      message: 'Authentication is required to perform this action.',
    );
  }
  return auth.authUserId;
}

/// Ensures the caller is authenticated AND holds the server-side admin scope.
UuidValue requireAdminUserId(Session session) {
  final authUserId = requireAuthUserId(session);
  if (!isSessionAdmin(session)) {
    throw CampusIssueException(
      code: 'forbidden',
      message: 'Administrator privileges are required for this action.',
    );
  }
  return authUserId;
}

/// Assigns initial scopes to a newly registered account strictly server-side.
///
/// Self-registered users always default to [CampusFixScopes.student]. Only
/// emails listed in the optional server-side `adminEmails` secret receive
/// [CampusFixScopes.admin].
Future<void> assignInitialRoleScopes(
  Session session, {
  required String email,
  required UuidValue authUserId,
  required Set<String> adminEmailAllowlist,
  Transaction? transaction,
}) async {
  final normalizedEmail = email.trim().toLowerCase();
  final isAllowlistedAdmin = adminEmailAllowlist.contains(normalizedEmail);
  final scopes = isAllowlistedAdmin
      ? {CampusFixScopes.student, CampusFixScopes.admin}
      : {CampusFixScopes.student};

  await AuthServices.instance.authUsers.update(
    session,
    authUserId: authUserId,
    scopes: scopes,
    transaction: transaction,
  );

  session.log(
    'Assigned initial CampusFix role ${isAllowlistedAdmin ? CampusFixRoles.admin : CampusFixRoles.student} to $authUserId',
    level: LogLevel.info,
  );
}

/// Configures Serverpod 4.2 authentication services for CampusFix using
/// `JwtConfigFromPasswords` and `EmailIdpConfigFromPasswords`.
void configureCampusFixAuth(Serverpod pod) {
  final adminAllowlist = parseAdminEmailAllowlist(
    pod.getPassword('adminEmails'),
  );

  pod.initializeAuthServices(
    tokenManagerBuilders: [
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode:
            (
              session, {
              required email,
              required accountRequestId,
              required verificationCode,
              required transaction,
            }) {
              final runMode = session.serverpod.runMode;
              if (runMode == 'development' || runMode == 'test') {
                session.log(
                  'CampusFix registration verification code for $email: $verificationCode',
                  level: LogLevel.info,
                );
              } else {
                session.log(
                  'Registration email provider not configured for runMode=$runMode (recipient redacted).',
                  level: LogLevel.warning,
                );
              }
            },
        sendPasswordResetVerificationCode:
            (
              session, {
              required email,
              required passwordResetRequestId,
              required verificationCode,
              required transaction,
            }) {
              final runMode = session.serverpod.runMode;
              if (runMode == 'development' || runMode == 'test') {
                session.log(
                  'CampusFix password reset verification code for $email: $verificationCode',
                  level: LogLevel.info,
                );
              } else {
                session.log(
                  'Password reset email provider not configured for runMode=$runMode (recipient redacted).',
                  level: LogLevel.warning,
                );
              }
            },
        onAfterAccountCreated:
            (
              session, {
              required email,
              required authUserId,
              required emailAccountId,
              required transaction,
            }) async {
              await assignInitialRoleScopes(
                session,
                email: email,
                authUserId: authUserId,
                adminEmailAllowlist: adminAllowlist,
                transaction: transaction,
              );
            },
      ),
    ],
  );
}
