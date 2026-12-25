import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../auth/campus_fix_auth.dart';
import '../campus_issues/campus_issue_constants.dart';
import '../generated/protocol.dart';

/// Multi-tenancy helpers for CampusFix organizations (campuses), domain-restricted
/// onboarding, backwards-compatible default-campus backfilling, and strict tenant isolation.
abstract final class TenantService {
  static const String defaultSlug = 'default';
  static const String defaultName = 'CampusFix Main Campus';
  static const String defaultPrimaryColorHex = '#2563EB';
  static const Set<String> reservedSlugs = {
    'default',
    'colleges',
    'college',
    'admin',
    'login',
    'register',
    'forgot-password',
    'create-account',
    'api',
    'c',
    'www',
    'app',
    'web',
    'staging',
    'insights',
    'mail',
    'cdn',
    'assets',
  };
  static const List<String> defaultBuildings = [
    'Central Library',
    'Block A',
    'Block B',
    'Hostel Block',
    'Admin Annex',
  ];

  // Ephemeral in-memory mapping from normalized email -> selected organizationId
  // between `startCampusRegistration` and `finishRegistration`.
  static final Map<String, ({int orgId, DateTime expiresAt})>
  _pendingCampusByEmail = <String, ({int orgId, DateTime expiresAt})>{};

  static void rememberPendingCampusForEmail(
    String email,
    int organizationId,
  ) {
    final normalized = email.trim().toLowerCase();
    final now = DateTime.now().toUtc();
    _pendingCampusByEmail.removeWhere((_, v) => now.isAfter(v.expiresAt));
    _pendingCampusByEmail[normalized] = (
      orgId: organizationId,
      expiresAt: now.add(const Duration(minutes: 30)),
    );
  }

  static int? peekPendingCampusForEmail(String email) {
    final normalized = email.trim().toLowerCase();
    final entry = _pendingCampusByEmail[normalized];
    if (entry == null || DateTime.now().toUtc().isAfter(entry.expiresAt)) {
      return null;
    }
    return entry.orgId;
  }

  static int? consumePendingCampusForEmail(String email) {
    final normalized = email.trim().toLowerCase();
    final entry = _pendingCampusByEmail.remove(normalized);
    if (entry == null || DateTime.now().toUtc().isAfter(entry.expiresAt)) {
      return null;
    }
    return entry.orgId;
  }

  /// Idempotently ensures the default CampusFix organization exists and
  /// backfills any pre-M11 records whose `organizationId` is null.
  static Future<Organization> ensureDefaultOrganization(
    Session session, {
    Transaction? transaction,
  }) async {
    var existing = await Organization.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(defaultSlug),
      transaction: transaction,
    );
    final now = DateTime.now().toUtc();
    existing ??= await Organization.db.insertRow(
      session,
      Organization(
        name: defaultName,
        slug: defaultSlug,
        allowedEmailDomains: null,
        requireDomainMatch: false,
        autoVerifyAllowedDomains: false,
        categoriesJson: jsonEncode(
          CampusIssueConstants.allowedCategories.toList(),
        ),
        buildingsJson: jsonEncode(defaultBuildings),
        adminEmailsJson: null,
        primaryColorHex: defaultPrimaryColorHex,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
      transaction: transaction,
    );

    final defaultOrgId = existing.id!;

    // Backfill pre-M11 null organizationId records safely without altering data.
    await _backfillNullOrganizationIds(
      session,
      defaultOrgId,
      transaction: transaction,
    );
    return existing;
  }

  static Future<void> _backfillNullOrganizationIds(
    Session session,
    int defaultOrgId, {
    Transaction? transaction,
  }) async {
    final orphanIssues = await CampusIssue.db.find(
      session,
      where: (t) => t.organizationId.equals(null),
      transaction: transaction,
    );
    for (final issue in orphanIssues) {
      await CampusIssue.db.updateRow(
        session,
        issue.copyWith(organizationId: defaultOrgId),
        columns: (t) => [t.organizationId],
        transaction: transaction,
      );
    }

    final orphanDepts = await CampusDepartment.db.find(
      session,
      where: (t) => t.organizationId.equals(null),
      transaction: transaction,
    );
    for (final dept in orphanDepts) {
      await CampusDepartment.db.updateRow(
        session,
        dept.copyWith(organizationId: defaultOrgId),
        columns: (t) => [t.organizationId],
        transaction: transaction,
      );
    }

    final orphanPolicies = await SlaPolicy.db.find(
      session,
      where: (t) => t.organizationId.equals(null),
      transaction: transaction,
    );
    for (final policy in orphanPolicies) {
      await SlaPolicy.db.updateRow(
        session,
        policy.copyWith(organizationId: defaultOrgId),
        columns: (t) => [t.organizationId],
        transaction: transaction,
      );
    }

    final orphanAudits = await RoleAuditLog.db.find(
      session,
      where: (t) => t.organizationId.equals(null),
      transaction: transaction,
    );
    for (final audit in orphanAudits) {
      await RoleAuditLog.db.updateRow(
        session,
        audit.copyWith(organizationId: defaultOrgId),
        columns: (t) => [t.organizationId],
        transaction: transaction,
      );
    }
  }

  /// Resolves an active [Organization] from [slug] (e.g. `/c/mit`) or subdomain
  /// [host] (e.g. `mit.campusfix.app`), falling back to the default campus.
  static Future<Organization> resolveCampus(
    Session session, {
    String? host,
    String? slug,
  }) async {
    final defaultOrg = await ensureDefaultOrganization(session);
    final candidateSlug =
        normalizeSlugOrNull(slug) ?? extractSlugFromHost(host);
    if (candidateSlug == null || candidateSlug == defaultSlug) {
      return defaultOrg;
    }

    final matched = await Organization.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(candidateSlug) & t.isActive.equals(true),
    );
    return matched ?? defaultOrg;
  }

  static List<String> normalizeStringList(
    List<String>? raw, {
    int maxItems = 50,
    int maxItemLength = 80,
  }) {
    if (raw == null || raw.isEmpty) return const [];
    final seen = <String>{};
    final result = <String>[];
    for (final entry in raw) {
      final clean = entry.trim();
      if (clean.isEmpty || clean.length > maxItemLength) continue;
      if (seen.add(clean.toLowerCase())) {
        result.add(clean);
        if (result.length >= maxItems) break;
      }
    }
    return result;
  }

  /// Resolves the active categories allowed for [org].
  static List<String> allowedCategoriesForOrg(Organization org) {
    final custom = parseStringList(org.categoriesJson);
    return custom.isEmpty
        ? CampusIssueConstants.allowedCategories.toList()
        : custom;
  }

  static String? normalizeSlugOrNull(String? raw) {
    if (raw == null) return null;
    final clean = raw.trim().toLowerCase();
    return clean.isEmpty ? null : clean;
  }

  static String requireValidSlug(String raw) {
    final clean = raw.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$').hasMatch(clean)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Campus slug must be 3–40 lowercase letters, numbers, or hyphens.',
      );
    }
    return clean;
  }

  static String requireCreatableSlug(String raw) {
    final clean = requireValidSlug(raw);
    if (reservedSlugs.contains(clean)) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Campus slug "$clean" is reserved. Choose a unique college identifier.',
      );
    }
    return clean;
  }

  static String? extractSlugFromHost(String? rawHost) {
    if (rawHost == null || rawHost.trim().isEmpty) return null;
    final hostWithoutPort = rawHost.trim().toLowerCase().split(':').first;
    if (hostWithoutPort == 'localhost' ||
        RegExp(r'^\d+\.\d+\.\d+\.\d+$').hasMatch(hostWithoutPort)) {
      return null;
    }
    final parts = hostWithoutPort
        .split('.')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length < 3) return null;
    final sub = parts.first;
    if (sub == 'www' ||
        sub == 'app' ||
        sub == 'api' ||
        sub == 'web' ||
        sub == 'staging' ||
        sub == 'insights' ||
        sub == 'admin' ||
        sub == 'cdn' ||
        sub == 'assets' ||
        sub == 'mail' ||
        sub == 'campusfix-jeeveshpara') {
      return null;
    }
    return sub;
  }

  static List<String> parseStringList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final trimmed = raw.trim();
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } on FormatException {
        // Fallback to delimiter splitting below.
      }
    }
    return trimmed
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static List<String> parseAllowedDomains(String? raw) => parseStringList(
    raw,
  ).map((d) => d.toLowerCase().replaceFirst(RegExp(r'^@'), '')).toList();

  static String? extractEmailDomain(String email) {
    final clean = email.trim().toLowerCase();
    final at = clean.lastIndexOf('@');
    if (at <= 0 || at == clean.length - 1) return null;
    return clean.substring(at + 1);
  }

  static bool isEmailAllowedForOrganization(Organization org, String email) {
    if (!org.requireDomainMatch) return true;
    final allowed = parseAllowedDomains(org.allowedEmailDomains);
    if (allowed.isEmpty) return false;
    final domain = extractEmailDomain(email);
    if (domain == null) return false;
    return allowed.contains(domain);
  }

  static bool isTenantAllowlistedAdmin(Organization org, String email) {
    final normalized = email.trim().toLowerCase();
    final admins = parseStringList(
      org.adminEmailsJson,
    ).map((e) => e.toLowerCase()).toSet();
    return admins.contains(normalized);
  }

  static TenantPublicConfig toPublicConfig(Organization org) {
    final categories = parseStringList(org.categoriesJson);
    final buildings = parseStringList(org.buildingsJson);
    return TenantPublicConfig(
      organizationId: org.id!,
      name: org.name,
      slug: org.slug,
      allowedEmailDomains: parseAllowedDomains(org.allowedEmailDomains),
      requireDomainMatch: org.requireDomainMatch,
      categories: categories.isEmpty
          ? CampusIssueConstants.allowedCategories.toList()
          : categories,
      buildings: buildings.isEmpty ? defaultBuildings : buildings,
      primaryColorHex: org.primaryColorHex,
    );
  }

  /// Resolves or lazily provisions the caller's active [OrganizationMember]
  /// row and returns `(organization, member)`.
  static Future<({Organization organization, OrganizationMember member})>
  requireCallerMembership(
    Session session,
    UuidValue authUserId, {
    Transaction? transaction,
  }) async {
    var member = await OrganizationMember.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderBy: (t) => t.joinedAt.desc(),
      transaction: transaction,
    );

    if (member == null) {
      final defaultOrg = await ensureDefaultOrganization(
        session,
        transaction: transaction,
      );
      final meta = await CampusUserMetadata.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(authUserId),
        transaction: transaction,
      );
      final role = session.authenticated?.scopes != null
          ? resolveRoleFromScopes(session.authenticated!.scopes)
          : CampusFixRoles.student;
      member = await OrganizationMember.db.insertRow(
        session,
        OrganizationMember(
          organizationId: defaultOrg.id!,
          authUserId: authUserId,
          role: role,
          departmentId: meta?.departmentId,
          joinedAt: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
      return (organization: defaultOrg, member: member);
    }

    final org = await Organization.db.findById(
      session,
      member.organizationId,
      transaction: transaction,
    );
    if (org == null || !org.isActive) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Your campus workspace is inactive or unavailable.',
      );
    }
    return (organization: org, member: member);
  }

  /// Resolves an existing target user's organization membership strictly
  /// without lazily writing a row under the caller's scopes.
  static Future<
    ({
      Organization organization,
      OrganizationMember? member,
      AuthUserModel authUser,
    })
  >
  resolveTargetUserMembership(
    Session session,
    UuidValue targetAuthUserId, {
    Transaction? transaction,
  }) async {
    final AuthUserModel targetUser;
    try {
      targetUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: targetAuthUserId,
        transaction: transaction,
      );
    } on AuthUserNotFoundException {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target user account was not found.',
      );
    }

    final member = await OrganizationMember.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(targetAuthUserId),
      orderBy: (t) => t.joinedAt.desc(),
      transaction: transaction,
    );

    if (member == null) {
      final defaultOrg = await ensureDefaultOrganization(
        session,
        transaction: transaction,
      );
      return (organization: defaultOrg, member: null, authUser: targetUser);
    }

    final org = await Organization.db.findById(
      session,
      member.organizationId,
      transaction: transaction,
    );
    if (org == null) {
      throw CampusIssueException(
        code: 'not_found',
        message: 'Target user campus workspace was not found.',
      );
    }
    return (organization: org, member: member, authUser: targetUser);
  }

  /// Records or updates the user's [OrganizationMember] row on signup/login.
  static Future<OrganizationMember> upsertMembership(
    Session session, {
    required int organizationId,
    required UuidValue authUserId,
    required String role,
    int? departmentId,
    Transaction? transaction,
  }) async {
    final existing = await OrganizationMember.db.findFirstRow(
      session,
      where: (t) =>
          t.organizationId.equals(organizationId) &
          t.authUserId.equals(authUserId),
      transaction: transaction,
    );
    if (existing != null) {
      return OrganizationMember.db.updateRow(
        session,
        existing.copyWith(
          role: role,
          departmentId: departmentId ?? existing.departmentId,
        ),
        transaction: transaction,
      );
    }
    return OrganizationMember.db.insertRow(
      session,
      OrganizationMember(
        organizationId: organizationId,
        authUserId: authUserId,
        role: role,
        departmentId: departmentId,
        joinedAt: DateTime.now().toUtc(),
      ),
      transaction: transaction,
    );
  }
}
