import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../campus_issues/campus_fix_ops_service.dart';
import '../campus_issues/campus_issue_constants.dart';
import '../generated/protocol.dart';
import '../organizations/tenant_service.dart';
import 'campus_fix_auth.dart';

/// Email/password identity provider endpoint for CampusFix with multi-tenant
/// campus domain enforcement, verified college self-onboarding, and per-campus
/// admin allowlist promotion.
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  /// Starts registration scoped to a target campus ([campusSlug]), enforcing
  /// `Organization.requireDomainMatch` & `allowedEmailDomains` server-side.
  Future<UuidValue> startCampusRegistration(
    Session session, {
    required String email,
    String? campusSlug,
  }) async {
    final org = await TenantService.resolveCampus(session, slug: campusSlug);
    if (!org.isActive) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Campus "${org.name}" is currently inactive.',
      );
    }

    if (!TenantService.isEmailAllowedForOrganization(org, email)) {
      final domains = TenantService.parseAllowedDomains(
        org.allowedEmailDomains,
      );
      throw CampusIssueException(
        code: 'domain_restricted',
        message:
            'Registration for ${org.name} requires a verified campus email domain (${domains.map((d) => '@$d').join(', ')}).',
      );
    }

    TenantService.rememberPendingCampusForEmail(email, org.id!);
    return super.startRegistration(session, email: email.trim());
  }

  /// Validates new college metadata and starts email OTP verification for the
  /// registering college administrator (`/college/register`).
  Future<UuidValue> startCollegeOnboarding(
    Session session, {
    required String email,
    required String collegeName,
    required String slug,
  }) async {
    final cleanCollegeName = collegeName.trim();
    if (cleanCollegeName.length < 2 || cleanCollegeName.length > 100) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'College name must be between 2 and 100 characters.',
      );
    }
    final cleanSlug = TenantService.requireCreatableSlug(slug);
    final cleanEmail = email.trim().toLowerCase();
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Please enter a valid institutional administrator email.',
      );
    }

    await TenantService.ensureDefaultOrganization(session);
    final existingOrg = await Organization.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(cleanSlug),
    );
    if (existingOrg != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'College portal slug "$cleanSlug" is already registered.',
      );
    }

    final existingAccount = await AuthServices.instance.emailIdp.admin
        .findAccount(session, email: cleanEmail);
    if (existingAccount != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Unable to start college onboarding with this email address. Please use a dedicated institutional administrator email.',
      );
    }

    return super.startRegistration(session, email: cleanEmail);
  }

  /// Completes verified email onboarding for a new college, creates the
  /// [Organization], seeds its departments & SLA policies, promotes the verified
  /// creator to `ADMIN` of that college only, and signs them in.
  Future<AuthSuccess> finishCollegeRegistration(
    Session session, {
    required String registrationToken,
    required String password,
    required String fullName,
    required String collegeName,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    List<String>? buildings,
  }) async {
    final cleanCollegeName = collegeName.trim();
    if (cleanCollegeName.length < 2 || cleanCollegeName.length > 100) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'College name must be between 2 and 100 characters.',
      );
    }
    final cleanSlug = TenantService.requireCreatableSlug(slug);
    final cleanFullName = fullName.trim();
    if (cleanFullName.length < 2 || cleanFullName.length > 100) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Administrator full name must be between 2 and 100 characters.',
      );
    }

    final cleanDomains = TenantService.parseAllowedDomains(allowedEmailDomains);
    if (requireDomainMatch && cleanDomains.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Provide at least one allowed email domain when restricting student signups.',
      );
    }

    await TenantService.ensureDefaultOrganization(session);
    final existingOrg = await Organization.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(cleanSlug),
    );
    if (existingOrg != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'College portal slug "$cleanSlug" is already registered.',
      );
    }

    final authSuccess = await super.finishRegistration(
      session,
      registrationToken: registrationToken,
      password: password,
    );

    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, authSuccess.authUserId);
    final verifiedEmail = profile?.email?.trim().toLowerCase();
    if (verifiedEmail != null && verifiedEmail.isNotEmpty) {
      TenantService.consumePendingCampusForEmail(verifiedEmail);
    }

    await AuthServices.instance.userProfiles.changeFullName(
      session,
      authSuccess.authUserId,
      cleanFullName,
    );

    final now = DateTime.now().toUtc();
    final cleanBuildings = TenantService.normalizeStringList(buildings);

    final createdOrg = await Organization.db.insertRow(
      session,
      Organization(
        name: cleanCollegeName,
        slug: cleanSlug,
        allowedEmailDomains: cleanDomains.isEmpty
            ? null
            : cleanDomains.join(','),
        requireDomainMatch: requireDomainMatch,
        autoVerifyAllowedDomains: false,
        categoriesJson: jsonEncode(
          CampusIssueConstants.allowedCategories.toList(),
        ),
        buildingsJson: jsonEncode(
          cleanBuildings.isEmpty
              ? TenantService.defaultBuildings
              : cleanBuildings,
        ),
        adminEmailsJson: verifiedEmail != null
            ? jsonEncode([verifiedEmail])
            : null,
        primaryColorHex: TenantService.defaultPrimaryColorHex,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await CampusFixOpsService.ensureDefaults(
      session,
      organizationId: createdOrg.id!,
    );

    // Promote creator strictly to ADMIN of their new college (never SUPER_ADMIN).
    final authUser = await AuthServices.instance.authUsers.get(
      session,
      authUserId: authSuccess.authUserId,
    );
    final isAlreadySuper = authUser.scopes.contains(CampusFixScopes.superAdmin);
    final nextScopes = {
      CampusFixScopes.student,
      CampusFixScopes.admin,
      if (isAlreadySuper) CampusFixScopes.superAdmin,
    };
    await AuthServices.instance.authUsers.update(
      session,
      authUserId: authSuccess.authUserId,
      scopes: nextScopes,
    );
    final effectiveRole = resolveRoleFromScopes(nextScopes);
    await OrganizationMember.db.deleteWhere(
      session,
      where: (t) =>
          t.authUserId.equals(authSuccess.authUserId) &
          t.organizationId.notEquals(createdOrg.id!),
    );
    await TenantService.upsertMembership(
      session,
      organizationId: createdOrg.id!,
      authUserId: authSuccess.authUserId,
      role: effectiveRole,
    );

    await CampusFixOpsService.recordGovernanceAudit(
      session,
      actorUserId: authSuccess.authUserId,
      targetUserId: authSuccess.authUserId,
      action: 'ORGANIZATION_CREATED',
      newValue: '${createdOrg.name} (${createdOrg.slug})',
      reason: 'Self-serve verified college onboarding',
      organizationId: createdOrg.id!,
    );

    if (verifiedEmail != null && verifiedEmail.isNotEmpty) {
      await AuthServices.instance.tokenManager.revokeAllTokens(
        session,
        authUserId: authSuccess.authUserId,
      );
      return super.login(
        session,
        email: verifiedEmail,
        password: password,
      );
    }
    return authSuccess;
  }

  @override
  Future<AuthSuccess> finishRegistration(
    Session session, {
    required String registrationToken,
    required String password,
  }) async {
    final authSuccess = await super.finishRegistration(
      session,
      registrationToken: registrationToken,
      password: password,
    );

    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, authSuccess.authUserId);
    final email = profile?.email?.trim().toLowerCase();
    final pendingOrgId = email != null
        ? TenantService.consumePendingCampusForEmail(email)
        : null;

    if (pendingOrgId != null) {
      final candidateOrg = await Organization.db.findById(
        session,
        pendingOrgId,
      );
      final org = (candidateOrg != null && candidateOrg.isActive)
          ? candidateOrg
          : await TenantService.ensureDefaultOrganization(session);
      var effectiveAuth = authSuccess;
      if (email != null && TenantService.isTenantAllowlistedAdmin(org, email)) {
        final promoted = await ensureAllowlistedAdminScopes(
          session,
          email: email,
          adminEmailAllowlist: {email},
          superAdminEmailAllowlist: resolveSuperAdminEmailAllowlist(
            session.serverpod,
          ),
        );
        if (promoted) {
          await AuthServices.instance.tokenManager.revokeAllTokens(
            session,
            authUserId: authSuccess.authUserId,
          );
          effectiveAuth = await super.login(
            session,
            email: email,
            password: password,
          );
        }
      }
      final authUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: effectiveAuth.authUserId,
      );
      await TenantService.upsertMembership(
        session,
        organizationId: org.id!,
        authUserId: effectiveAuth.authUserId,
        role: resolveRoleFromScopes(authUser.scopes),
      );
      return effectiveAuth;
    }

    return authSuccess;
  }

  @override
  Future<AuthSuccess> login(
    Session session, {
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final allowlist = resolveAdminEmailAllowlist(session.serverpod);
    final superAdminAllowlist = resolveSuperAdminEmailAllowlist(
      session.serverpod,
    );

    final preAccount = await AuthServices.instance.emailIdp.admin.findAccount(
      session,
      email: cleanEmail,
    );
    var combinedAdminAllowlist = allowlist;
    if (preAccount != null) {
      final targetResolved = await TenantService.resolveTargetUserMembership(
        session,
        preAccount.authUserId,
      );
      if (TenantService.isTenantAllowlistedAdmin(
        targetResolved.organization,
        cleanEmail,
      )) {
        combinedAdminAllowlist = {...allowlist, cleanEmail};
      }
    }

    await ensureAllowlistedAdminScopes(
      session,
      email: cleanEmail,
      adminEmailAllowlist: combinedAdminAllowlist,
      superAdminEmailAllowlist: superAdminAllowlist,
    );

    final authSuccess = await super.login(
      session,
      email: email,
      password: password,
    );

    await TenantService.requireCallerMembership(
      session,
      authSuccess.authUserId,
    );
    return authSuccess;
  }
}
