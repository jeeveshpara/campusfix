/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:campusfix_client/src/protocol/protocol.dart' as _iwem53fa;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class TenantPublicConfig
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TenantPublicConfig._({
    required this.organizationId,
    required this.name,
    required this.slug,
    required this.allowedEmailDomains,
    required this.requireDomainMatch,
    required this.categories,
    required this.buildings,
    this.primaryColorHex,
  });

  factory TenantPublicConfig({
    required int organizationId,
    required String name,
    required String slug,
    required List<String> allowedEmailDomains,
    required bool requireDomainMatch,
    required List<String> categories,
    required List<String> buildings,
    String? primaryColorHex,
  }) = _TenantPublicConfigImpl;

  factory TenantPublicConfig.fromJson(Map<String, dynamic> jsonSerialization) {
    return TenantPublicConfig(
      organizationId: jsonSerialization['organizationId'] as int,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      allowedEmailDomains: _iwem53fa.Protocol().deserialize<List<String>>(
        jsonSerialization['allowedEmailDomains'],
      ),
      requireDomainMatch: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['requireDomainMatch'],
      ),
      categories: _iwem53fa.Protocol().deserialize<List<String>>(
        jsonSerialization['categories'],
      ),
      buildings: _iwem53fa.Protocol().deserialize<List<String>>(
        jsonSerialization['buildings'],
      ),
      primaryColorHex: jsonSerialization['primaryColorHex'] as String?,
    );
  }

  int organizationId;

  String name;

  String slug;

  List<String> allowedEmailDomains;

  bool requireDomainMatch;

  List<String> categories;

  List<String> buildings;

  String? primaryColorHex;

  /// Returns a shallow copy of this [TenantPublicConfig]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TenantPublicConfig copyWith({
    int? organizationId,
    String? name,
    String? slug,
    List<String>? allowedEmailDomains,
    bool? requireDomainMatch,
    List<String>? categories,
    List<String>? buildings,
    String? primaryColorHex,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TenantPublicConfig',
      'organizationId': organizationId,
      'name': name,
      'slug': slug,
      'allowedEmailDomains': allowedEmailDomains.toJson(),
      'requireDomainMatch': requireDomainMatch,
      'categories': categories.toJson(),
      'buildings': buildings.toJson(),
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TenantPublicConfig',
      'organizationId': organizationId,
      'name': name,
      'slug': slug,
      'allowedEmailDomains': allowedEmailDomains.toJson(),
      'requireDomainMatch': requireDomainMatch,
      'categories': categories.toJson(),
      'buildings': buildings.toJson(),
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TenantPublicConfigImpl extends TenantPublicConfig {
  _TenantPublicConfigImpl({
    required int organizationId,
    required String name,
    required String slug,
    required List<String> allowedEmailDomains,
    required bool requireDomainMatch,
    required List<String> categories,
    required List<String> buildings,
    String? primaryColorHex,
  }) : super._(
         organizationId: organizationId,
         name: name,
         slug: slug,
         allowedEmailDomains: allowedEmailDomains,
         requireDomainMatch: requireDomainMatch,
         categories: categories,
         buildings: buildings,
         primaryColorHex: primaryColorHex,
       );

  /// Returns a shallow copy of this [TenantPublicConfig]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TenantPublicConfig copyWith({
    int? organizationId,
    String? name,
    String? slug,
    List<String>? allowedEmailDomains,
    bool? requireDomainMatch,
    List<String>? categories,
    List<String>? buildings,
    Object? primaryColorHex = _Undefined,
  }) {
    return TenantPublicConfig(
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      allowedEmailDomains:
          allowedEmailDomains ??
          this.allowedEmailDomains.map((e0) => e0).toList(),
      requireDomainMatch: requireDomainMatch ?? this.requireDomainMatch,
      categories: categories ?? this.categories.map((e0) => e0).toList(),
      buildings: buildings ?? this.buildings.map((e0) => e0).toList(),
      primaryColorHex: primaryColorHex is String?
          ? primaryColorHex
          : this.primaryColorHex,
    );
  }
}
