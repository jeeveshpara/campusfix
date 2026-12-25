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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Organization
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Organization._({
    this.id,
    required this.name,
    required this.slug,
    this.allowedEmailDomains,
    required this.requireDomainMatch,
    required this.autoVerifyAllowedDomains,
    this.categoriesJson,
    this.buildingsJson,
    this.adminEmailsJson,
    this.primaryColorHex,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  factory Organization({
    int? id,
    required String name,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    required bool autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    required bool isActive,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _OrganizationImpl;

  factory Organization.fromJson(Map<String, dynamic> jsonSerialization) {
    return Organization(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      allowedEmailDomains: jsonSerialization['allowedEmailDomains'] as String?,
      requireDomainMatch: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['requireDomainMatch'],
      ),
      autoVerifyAllowedDomains: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['autoVerifyAllowedDomains'],
      ),
      categoriesJson: jsonSerialization['categoriesJson'] as String?,
      buildingsJson: jsonSerialization['buildingsJson'] as String?,
      adminEmailsJson: jsonSerialization['adminEmailsJson'] as String?,
      primaryColorHex: jsonSerialization['primaryColorHex'] as String?,
      isActive: _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String slug;

  String? allowedEmailDomains;

  bool requireDomainMatch;

  bool autoVerifyAllowedDomains;

  String? categoriesJson;

  String? buildingsJson;

  String? adminEmailsJson;

  String? primaryColorHex;

  bool isActive;

  DateTime createdAt;

  DateTime? updatedAt;

  /// Returns a shallow copy of this [Organization]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Organization copyWith({
    int? id,
    String? name,
    String? slug,
    String? allowedEmailDomains,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Organization',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (allowedEmailDomains != null)
        'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      if (categoriesJson != null) 'categoriesJson': categoriesJson,
      if (buildingsJson != null) 'buildingsJson': buildingsJson,
      if (adminEmailsJson != null) 'adminEmailsJson': adminEmailsJson,
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Organization',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (allowedEmailDomains != null)
        'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      if (categoriesJson != null) 'categoriesJson': categoriesJson,
      if (buildingsJson != null) 'buildingsJson': buildingsJson,
      if (adminEmailsJson != null) 'adminEmailsJson': adminEmailsJson,
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrganizationImpl extends Organization {
  _OrganizationImpl({
    int? id,
    required String name,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    required bool autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    required bool isActive,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         allowedEmailDomains: allowedEmailDomains,
         requireDomainMatch: requireDomainMatch,
         autoVerifyAllowedDomains: autoVerifyAllowedDomains,
         categoriesJson: categoriesJson,
         buildingsJson: buildingsJson,
         adminEmailsJson: adminEmailsJson,
         primaryColorHex: primaryColorHex,
         isActive: isActive,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Organization]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Organization copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    Object? allowedEmailDomains = _Undefined,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    Object? categoriesJson = _Undefined,
    Object? buildingsJson = _Undefined,
    Object? adminEmailsJson = _Undefined,
    Object? primaryColorHex = _Undefined,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Organization(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      allowedEmailDomains: allowedEmailDomains is String?
          ? allowedEmailDomains
          : this.allowedEmailDomains,
      requireDomainMatch: requireDomainMatch ?? this.requireDomainMatch,
      autoVerifyAllowedDomains:
          autoVerifyAllowedDomains ?? this.autoVerifyAllowedDomains,
      categoriesJson: categoriesJson is String?
          ? categoriesJson
          : this.categoriesJson,
      buildingsJson: buildingsJson is String?
          ? buildingsJson
          : this.buildingsJson,
      adminEmailsJson: adminEmailsJson is String?
          ? adminEmailsJson
          : this.adminEmailsJson,
      primaryColorHex: primaryColorHex is String?
          ? primaryColorHex
          : this.primaryColorHex,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt is _isc.UndefinedSentinel
          ? this.updatedAt
          : updatedAt,
    );
  }
}
