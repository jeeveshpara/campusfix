import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../auth/campus_fix_auth.dart';
import '../campus_issues/campus_fix_ops_service.dart';
import '../campus_issues/campus_issue_constants.dart';
import '../generated/protocol.dart';
import 'tenant_service.dart';

/// Multi-tenant campus resolution (public) and organization onboarding /
/// tenant configuration management (Admin / SuperAdmin).
class TenantConfigEndpoint extends Endpoint {
  /// Publicly resolves campus configuration from [slug] (`/c/<slug>`) or
  /// [host] subdomain (`mit.campusfix.app`), falling back to the default campus.
  Future<TenantPublicConfig> resolveCampus(
    Session session, {
    String? host,
    String? slug,
  }) async {
    final org = await TenantService.resolveCampus(
      session,
      host: host,
      slug: slug,
    );
    return TenantService.toPublicConfig(org);
  }

  /// Public directory of active campuses for onboarding and campus switching.
  Future<List<TenantPublicConfig>> listActiveCampuses(Session session) async {
    await TenantService.ensureDefaultOrganization(session);
    final orgs = await Organization.db.find(
      session,
      where: (t) => t.isActive.equals(true),
      orderBy: (t) => t.id,
    );
    return orgs.map(TenantService.toPublicConfig).toList();
  }

  /// Lists all provisioned campuses including inactive workspaces (`SUPER_ADMIN` only).
  Future<List<Organization>> listAllOrganizations(Session session) async {
    requireSuperAdminUserId(session);
    await TenantService.ensureDefaultOrganization(session);
    return Organization.db.find(session, orderBy: (t) => t.id);
  }

  /// Returns the caller's full active [Organization] settings (Admin-only).
  Future<Organization> getMyOrganization(Session session) async {
    final actorId = requireAdminUserId(session);
    final membership = await TenantService.requireCallerMembership(
      session,
      actorId,
    );
    return membership.organization;
  }

  /// Provisions a new campus workspace (`SUPER_ADMIN` only) and immediately
  /// seeds its default departments and SLA policies.
  Future<Organization> createOrganization(
    Session session, {
    required String name,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    bool autoVerifyAllowedDomains = false,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
  }) async {
    final actorId = requireSuperAdminUserId(session);
    final cleanName = name.trim();
    if (cleanName.length < 2 || cleanName.length > 100) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Campus name must be between 2 and 100 characters.',
      );
    }
    final cleanSlug = TenantService.requireCreatableSlug(slug);

    final duplicate = await Organization.db.findFirstRow(
      session,
      where: (t) => t.slug.equals(cleanSlug),
    );
    if (duplicate != null) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Campus slug "$cleanSlug" is already taken.',
      );
    }

    final cleanDomains = TenantService.parseAllowedDomains(allowedEmailDomains);
    if (requireDomainMatch && cleanDomains.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Provide at least one allowed email domain when domain restriction is enabled.',
      );
    }

    final cleanCategories = TenantService.normalizeStringList(categories);
    final cleanBuildings = TenantService.normalizeStringList(buildings);
    final cleanAdmins = TenantService.normalizeStringList(
      adminEmails,
      maxItemLength: 160,
    ).map((e) => e.toLowerCase()).toList();
    final now = DateTime.now().toUtc();
    final created = await Organization.db.insertRow(
      session,
      Organization(
        name: cleanName,
        slug: cleanSlug,
        allowedEmailDomains: cleanDomains.isEmpty
            ? null
            : cleanDomains.join(','),
        requireDomainMatch: requireDomainMatch,
        autoVerifyAllowedDomains: autoVerifyAllowedDomains,
        categoriesJson: jsonEncode(
          cleanCategories.isNotEmpty
              ? cleanCategories
              : CampusIssueConstants.allowedCategories.toList(),
        ),
        buildingsJson: jsonEncode(
          cleanBuildings.isNotEmpty
              ? cleanBuildings
              : TenantService.defaultBuildings,
        ),
        adminEmailsJson: cleanAdmins.isNotEmpty
            ? jsonEncode(cleanAdmins)
            : null,
        primaryColorHex:
            _cleanHex(primaryColorHex) ?? TenantService.defaultPrimaryColorHex,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await CampusFixOpsService.ensureDefaults(
      session,
      organizationId: created.id!,
    );

    await CampusFixOpsService.recordGovernanceAudit(
      session,
      actorUserId: actorId,
      targetUserId: actorId,
      action: 'ORGANIZATION_CREATED',
      newValue: '${created.name} (${created.slug})',
      organizationId: created.id!,
    );

    return created;
  }

  /// Updates the caller's own campus settings (Admin-only). Only `SUPER_ADMIN`
  /// may toggle `isActive`.
  Future<Organization> updateMyOrganization(
    Session session, {
    String? name,
    String? allowedEmailDomains,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
    bool? isActive,
  }) async {
    final actorId = requireAdminUserId(session);
    final membership = await TenantService.requireCallerMembership(
      session,
      actorId,
    );
    final org = membership.organization;

    if (isActive != null && !isSessionSuperAdmin(session)) {
      throw CampusIssueException(
        code: 'forbidden',
        message: 'Only SuperAdmins can activate or suspend campus workspaces.',
      );
    }

    final nextName = name != null ? name.trim() : org.name;
    if (nextName.length < 2 || nextName.length > 100) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'Campus name must be between 2 and 100 characters.',
      );
    }

    final nextDomains = allowedEmailDomains != null
        ? TenantService.parseAllowedDomains(allowedEmailDomains)
        : TenantService.parseAllowedDomains(org.allowedEmailDomains);
    final nextRequireMatch = requireDomainMatch ?? org.requireDomainMatch;
    if (nextRequireMatch && nextDomains.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message:
            'Provide at least one allowed email domain before enabling domain restriction.',
      );
    }

    final cleanCategories = categories != null
        ? TenantService.normalizeStringList(categories)
        : null;
    if (cleanCategories != null && cleanCategories.isEmpty) {
      throw CampusIssueException(
        code: 'validation_error',
        message: 'At least one issue category is required.',
      );
    }
    final cleanBuildings = buildings != null
        ? TenantService.normalizeStringList(buildings)
        : null;
    final cleanAdmins = adminEmails != null
        ? TenantService.normalizeStringList(
            adminEmails,
            maxItemLength: 160,
          ).map((e) => e.toLowerCase()).toList()
        : null;

    final updated = await Organization.db.updateRow(
      session,
      org.copyWith(
        name: nextName,
        allowedEmailDomains: nextDomains.isEmpty ? null : nextDomains.join(','),
        requireDomainMatch: nextRequireMatch,
        autoVerifyAllowedDomains:
            autoVerifyAllowedDomains ?? org.autoVerifyAllowedDomains,
        categoriesJson: cleanCategories != null
            ? jsonEncode(cleanCategories)
            : org.categoriesJson,
        buildingsJson: cleanBuildings != null
            ? jsonEncode(cleanBuildings)
            : org.buildingsJson,
        adminEmailsJson: cleanAdmins != null
            ? (cleanAdmins.isEmpty ? null : jsonEncode(cleanAdmins))
            : org.adminEmailsJson,
        primaryColorHex: primaryColorHex != null
            ? (_cleanHex(primaryColorHex) ?? org.primaryColorHex)
            : org.primaryColorHex,
        isActive: isActive ?? org.isActive,
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    if (adminEmails != null ||
        requireDomainMatch != null ||
        isActive != null ||
        allowedEmailDomains != null) {
      await CampusFixOpsService.recordGovernanceAudit(
        session,
        actorUserId: actorId,
        targetUserId: actorId,
        action: 'ORGANIZATION_UPDATED',
        previousValue:
            'domains=${org.allowedEmailDomains ?? 'any'}, match=${org.requireDomainMatch}, active=${org.isActive}',
        newValue:
            'domains=${updated.allowedEmailDomains ?? 'any'}, match=${updated.requireDomainMatch}, active=${updated.isActive}',
        organizationId: updated.id!,
      );
    }

    return updated;
  }

  String? _cleanHex(String? raw) {
    if (raw == null) return null;
    final clean = raw.trim();
    if (RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(clean)) return clean;
    return null;
  }
}
