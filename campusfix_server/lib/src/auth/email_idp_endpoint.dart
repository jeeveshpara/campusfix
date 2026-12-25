import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'campus_fix_auth.dart';

/// Email/password identity provider endpoint for CampusFix.
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  @override
  Future<AuthSuccess> login(
    Session session, {
    required String email,
    required String password,
  }) async {
    final allowlist = resolveAdminEmailAllowlist(session.serverpod);
    final superAdminAllowlist = resolveSuperAdminEmailAllowlist(
      session.serverpod,
    );
    await ensureAllowlistedAdminScopes(
      session,
      email: email,
      adminEmailAllowlist: allowlist,
      superAdminEmailAllowlist: superAdminAllowlist,
    );
    return super.login(
      session,
      email: email,
      password: password,
    );
  }
}
