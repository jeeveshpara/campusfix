import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';
import '../organizations/tenant_service.dart';
import 'campus_fix_email_sender.dart';

/// Serverpod scopes representing CampusFix RBAC roles.
abstract final class CampusFixScopes {
  static const Scope student = Scope('student');
  static const Scope technician = Scope('technician');
  static const Scope admin = Scope('admin');
  static const Scope superAdmin = Scope('super_admin');
}

/// Public role labels returned to clients.
abstract final class CampusFixRoles {
  static const String student = 'STUDENT';
  static const String technician = 'TECHNICIAN';
  static const String admin = 'ADMIN';
  static const String superAdmin = 'SUPER_ADMIN';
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
  if (scopes.contains(CampusFixScopes.superAdmin)) {
    return CampusFixRoles.superAdmin;
  }
  if (scopes.contains(CampusFixScopes.admin) || scopes.contains(Scope.admin)) {
    return CampusFixRoles.admin;
  }
  if (scopes.contains(CampusFixScopes.technician)) {
    return CampusFixRoles.technician;
  }
  return CampusFixRoles.student;
}

/// Returns `true` when [session] holds an authenticated administrator scope.
bool isSessionAdmin(Session session) {
  final auth = session.authenticated;
  if (auth == null) return false;
  return auth.scopes.contains(CampusFixScopes.superAdmin) ||
      auth.scopes.contains(CampusFixScopes.admin) ||
      auth.scopes.contains(Scope.admin);
}

/// Returns `true` when [session] holds a Technician scope (excluding full Admin).
bool isSessionTechnician(Session session) {
  final auth = session.authenticated;
  if (auth == null) return false;
  return !isSessionAdmin(session) &&
      auth.scopes.contains(CampusFixScopes.technician);
}

/// Returns `true` when [session] holds Operations Staff privileges (`ADMIN`,
/// `SUPER_ADMIN`, or `TECHNICIAN`).
bool isSessionStaff(Session session) =>
    isSessionAdmin(session) || isSessionTechnician(session);

/// Ensures the caller is authenticated AND holds Operations Staff privileges.
UuidValue requireStaffUserId(Session session) {
  final authUserId = requireAuthUserId(session);
  if (!isSessionStaff(session)) {
    throw CampusIssueException(
      code: 'forbidden',
      message: 'Operations staff privileges are required for this action.',
    );
  }
  return authUserId;
}

/// Returns `true` when [session] holds the SuperAdmin scope.
bool isSessionSuperAdmin(Session session) {
  final auth = session.authenticated;
  if (auth == null) return false;
  return auth.scopes.contains(CampusFixScopes.superAdmin);
}

final Map<UuidValue, ({bool blocked, DateTime expiresAt})> _blockedUserCache =
    <UuidValue, ({bool blocked, DateTime expiresAt})>{};

/// Updates the short-TTL blocked-user cache immediately after `setUserBlocked`.
void setBlockedUserCache(UuidValue authUserId, bool blocked) {
  final now = DateTime.now().toUtc();
  _blockedUserCache.removeWhere((_, entry) => now.isAfter(entry.expiresAt));
  _blockedUserCache[authUserId] = (
    blocked: blocked,
    expiresAt: now.add(const Duration(seconds: 5)),
  );
}

/// Clears the cached blocked state (useful in tests or immediate reloads).
void clearBlockedUserCache() => _blockedUserCache.clear();

/// Checks authoritatively whether [authUserId] is suspended/blocked.
Future<bool> isCampusUserBlocked(
  Session session,
  UuidValue authUserId,
) async {
  final now = DateTime.now().toUtc();
  final cached = _blockedUserCache[authUserId];
  if (cached != null && !now.isAfter(cached.expiresAt)) {
    return cached.blocked;
  }
  try {
    final user = await AuthServices.instance.authUsers.get(
      session,
      authUserId: authUserId,
    );
    setBlockedUserCache(authUserId, user.blocked);
    return user.blocked;
  } on AuthUserNotFoundException {
    return true;
  }
}

/// Ensures [authUserId] is active (`!blocked`) at request/stream start.
Future<void> ensureUserNotBlocked(
  Session session,
  UuidValue authUserId,
) async {
  if (await isCampusUserBlocked(session, authUserId)) {
    throw CampusIssueException(
      code: 'forbidden',
      message:
          'Your account has been suspended. Contact campus administration.',
    );
  }
}

/// Ensures the caller holds SuperAdmin privileges.
UuidValue requireSuperAdminUserId(Session session) {
  final authUserId = requireAuthUserId(session);
  if (!isSessionSuperAdmin(session)) {
    throw CampusIssueException(
      code: 'forbidden',
      message: 'SuperAdmin privileges are required for this action.',
    );
  }
  return authUserId;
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
/// Self-registered users always default to [CampusFixScopes.student]. Emails
/// in [superAdminEmailAllowlist] receive [CampusFixScopes.superAdmin] +
/// [CampusFixScopes.admin]; emails in [adminEmailAllowlist] receive
/// [CampusFixScopes.admin].
Future<void> assignInitialRoleScopes(
  Session session, {
  required String email,
  required UuidValue authUserId,
  required Set<String> adminEmailAllowlist,
  Set<String> superAdminEmailAllowlist = const {},
  Transaction? transaction,
}) async {
  final normalizedEmail = email.trim().toLowerCase();
  final isAllowlistedSuperAdmin = superAdminEmailAllowlist.contains(
    normalizedEmail,
  );
  final isAllowlistedAdmin =
      isAllowlistedSuperAdmin || adminEmailAllowlist.contains(normalizedEmail);
  final scopes = isAllowlistedSuperAdmin
      ? {
          CampusFixScopes.student,
          CampusFixScopes.admin,
          CampusFixScopes.superAdmin,
        }
      : isAllowlistedAdmin
      ? {CampusFixScopes.student, CampusFixScopes.admin}
      : {CampusFixScopes.student};
  final assignedRole = isAllowlistedSuperAdmin
      ? CampusFixRoles.superAdmin
      : isAllowlistedAdmin
      ? CampusFixRoles.admin
      : CampusFixRoles.student;

  await AuthServices.instance.authUsers.update(
    session,
    authUserId: authUserId,
    scopes: scopes,
    transaction: transaction,
  );

  session.log(
    'Assigned initial CampusFix role $assignedRole to $authUserId',
    level: LogLevel.info,
  );
}

/// Resolves the normalized admin email allowlist from Serverpod's password
/// store (`adminEmails`) or `CAMPUSFIX_ADMIN_EMAILS`.
Set<String> resolveAdminEmailAllowlist(
  Serverpod pod, {
  Map<String, String>? environment,
}) {
  final fromPod = pod.getPassword('adminEmails')?.trim();
  if (fromPod != null && fromPod.isNotEmpty) {
    return parseAdminEmailAllowlist(fromPod);
  }
  final env = environment ?? Platform.environment;
  return parseAdminEmailAllowlist(env['CAMPUSFIX_ADMIN_EMAILS']);
}

/// Resolves the normalized SuperAdmin email allowlist from Serverpod's password
/// store (`superAdminEmails`) or `CAMPUSFIX_SUPER_ADMIN_EMAILS`.
Set<String> resolveSuperAdminEmailAllowlist(
  Serverpod pod, {
  Map<String, String>? environment,
}) {
  final fromPod = pod.getPassword('superAdminEmails')?.trim();
  if (fromPod != null && fromPod.isNotEmpty) {
    return parseAdminEmailAllowlist(fromPod);
  }
  final env = environment ?? Platform.environment;
  return parseAdminEmailAllowlist(env['CAMPUSFIX_SUPER_ADMIN_EMAILS']);
}

/// Ensures an existing email account listed in [superAdminEmailAllowlist] or
/// [adminEmailAllowlist] holds the corresponding server-side scopes.
Future<bool> ensureAllowlistedAdminScopes(
  Session session, {
  required String email,
  required Set<String> adminEmailAllowlist,
  Set<String> superAdminEmailAllowlist = const {},
  Transaction? transaction,
}) async {
  final normalizedEmail = email.trim().toLowerCase();
  final shouldBeSuperAdmin = superAdminEmailAllowlist.contains(normalizedEmail);
  final shouldBeAdmin =
      shouldBeSuperAdmin || adminEmailAllowlist.contains(normalizedEmail);
  if (!shouldBeAdmin) {
    return false;
  }

  final account = await AuthServices.instance.emailIdp.admin.findAccount(
    session,
    email: normalizedEmail,
    transaction: transaction,
  );
  if (account == null) {
    return false;
  }

  final AuthUserModel authUser;
  try {
    authUser = await AuthServices.instance.authUsers.get(
      session,
      authUserId: account.authUserId,
      transaction: transaction,
    );
  } on AuthUserNotFoundException {
    return false;
  }

  if (authUser.blocked) {
    return false;
  }

  final hasAdmin = authUser.scopes.contains(CampusFixScopes.admin);
  final hasSuperAdmin = authUser.scopes.contains(CampusFixScopes.superAdmin);
  if (hasAdmin && (!shouldBeSuperAdmin || hasSuperAdmin)) {
    return false;
  }

  final nextScopes = {
    ...authUser.scopes,
    CampusFixScopes.student,
    CampusFixScopes.admin,
    if (shouldBeSuperAdmin) CampusFixScopes.superAdmin,
  };

  await AuthServices.instance.authUsers.update(
    session,
    authUserId: account.authUserId,
    scopes: nextScopes,
    transaction: transaction,
  );

  final member = await OrganizationMember.db.findFirstRow(
    session,
    where: (t) => t.authUserId.equals(account.authUserId),
    orderBy: (t) => t.joinedAt.desc(),
    transaction: transaction,
  );
  if (member != null) {
    final nextRole = resolveRoleFromScopes(nextScopes);
    if (member.role != nextRole) {
      await OrganizationMember.db.updateRow(
        session,
        member.copyWith(role: nextRole),
        columns: (t) => [t.role],
        transaction: transaction,
      );
    }
  }

  session.log(
    'Promoted allowlisted CampusFix ${shouldBeSuperAdmin ? CampusFixRoles.superAdmin : CampusFixRoles.admin} ${account.authUserId}',
    level: LogLevel.info,
  );
  return true;
}

/// Synchronizes scopes for all currently registered emails in the server's
/// `adminEmails` and `superAdminEmails` allowlists on startup.
Future<void> syncAllAllowlistedAdminScopes(Serverpod pod) async {
  final adminAllowlist = resolveAdminEmailAllowlist(pod);
  final superAdminAllowlist = resolveSuperAdminEmailAllowlist(pod);
  final combined = {...adminAllowlist, ...superAdminAllowlist};
  if (combined.isEmpty) return;

  final session = await pod.createSession();
  try {
    for (final email in combined) {
      await ensureAllowlistedAdminScopes(
        session,
        email: email,
        adminEmailAllowlist: adminAllowlist,
        superAdminEmailAllowlist: superAdminAllowlist,
      );
    }
  } catch (error, stackTrace) {
    session.log(
      'Unable to synchronize allowlisted admin scopes at startup: $error',
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    );
  } finally {
    await session.close();
  }
}

/// Configures Serverpod 4.2 authentication services for CampusFix using
/// `JwtConfigFromPasswords` and either a custom HTTPS email provider (when
/// `emailApiKey`/`resendApiKey`/`sendgridApiKey`/`brevoApiKey` + `emailFrom`
/// are set) or Serverpod Cloud's built-in `ServerpodCloudEmailIdpConfig`
/// (`scloudAuthEmailKey` in staging/production, `session.alert` in dev/test).
void configureCampusFixAuth(Serverpod pod) {
  final adminAllowlist = resolveAdminEmailAllowlist(pod);
  final superAdminAllowlist = resolveSuperAdminEmailAllowlist(pod);
  final customEmailConfig = resolveCustomEmailConfig(pod);

  Future<void> onAfterAccountCreated(
    Session session, {
    required String email,
    required UuidValue authUserId,
    required UuidValue emailAccountId,
    required Transaction? transaction,
  }) async {
    final defaultOrg = await TenantService.ensureDefaultOrganization(
      session,
      transaction: transaction,
    );
    final pendingOrgId = TenantService.peekPendingCampusForEmail(email);
    final targetOrg = pendingOrgId != null
        ? (await Organization.db.findById(
                session,
                pendingOrgId,
                transaction: transaction,
              )) ??
              defaultOrg
        : defaultOrg;

    final tenantAdminEmails = TenantService.parseStringList(
      targetOrg.adminEmailsJson,
    ).map((e) => e.toLowerCase()).toSet();
    final combinedAdminAllowlist = {...adminAllowlist, ...tenantAdminEmails};

    await assignInitialRoleScopes(
      session,
      email: email,
      authUserId: authUserId,
      adminEmailAllowlist: combinedAdminAllowlist,
      superAdminEmailAllowlist: superAdminAllowlist,
      transaction: transaction,
    );

    final updatedUser = await AuthServices.instance.authUsers.get(
      session,
      authUserId: authUserId,
      transaction: transaction,
    );
    await TenantService.upsertMembership(
      session,
      organizationId: targetOrg.id!,
      authUserId: authUserId,
      role: resolveRoleFromScopes(updatedUser.scopes),
      transaction: transaction,
    );
  }

  final EmailIdpConfig emailIdpConfig;
  if (customEmailConfig != null) {
    final sender = CustomHttpEmailSender(config: customEmailConfig);
    emailIdpConfig = EmailIdpConfigFromPasswords(
      sendRegistrationVerificationCode:
          (
            session, {
            required email,
            required accountRequestId,
            required verificationCode,
            required transaction,
          }) => sender.sendVerificationCode(
            session,
            purpose: CampusFixEmailPurpose.registration,
            email: email,
            code: verificationCode,
          ),
      sendPasswordResetVerificationCode:
          (
            session, {
            required email,
            required passwordResetRequestId,
            required verificationCode,
            required transaction,
          }) => sender.sendVerificationCode(
            session,
            purpose: CampusFixEmailPurpose.passwordReset,
            email: email,
            code: verificationCode,
          ),
      onAfterAccountCreated: onAfterAccountCreated,
    );
  } else {
    emailIdpConfig = ServerpodCloudEmailIdpConfig(
      appDisplayName: 'CampusFix',
      runMode: pod.runMode,
      onAfterAccountCreated: onAfterAccountCreated,
    );
  }

  pod.initializeAuthServices(
    tokenManagerBuilders: [
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [emailIdpConfig],
  );

  // Enforce AuthUser.blocked immediately even for in-flight JWTs before expiry.
  final baseAuthHandler = pod.authenticationHandler;
  if (baseAuthHandler != null) {
    pod.authenticationHandler = (Session session, String token) async {
      final authInfo = await baseAuthHandler(session, token);
      if (authInfo == null) return null;
      if (await isCampusUserBlocked(session, authInfo.authUserId)) {
        return null;
      }
      return authInfo;
    };
  }
}
