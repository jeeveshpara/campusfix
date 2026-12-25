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
import '../organizations/organization.dart' as _imqecrcy;

abstract class CampusDepartment
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusDepartment._({
    this.id,
    this.organizationId,
    this.organization,
    required this.code,
    required this.name,
    this.description,
    required this.defaultCategories,
    required this.isActive,
    required this.createdAt,
  });

  factory CampusDepartment({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String code,
    required String name,
    String? description,
    required String defaultCategories,
    required bool isActive,
    required DateTime createdAt,
  }) = _CampusDepartmentImpl;

  factory CampusDepartment.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusDepartment(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      defaultCategories: jsonSerialization['defaultCategories'] as String,
      isActive: _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int? organizationId;

  _imqecrcy.Organization? organization;

  String code;

  String name;

  String? description;

  String defaultCategories;

  bool isActive;

  DateTime createdAt;

  /// Returns a shallow copy of this [CampusDepartment]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusDepartment copyWith({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusDepartment$organization(),
    String? code,
    String? name,
    String? description,
    String? defaultCategories,
    bool? isActive,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusDepartment',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
      'code': code,
      'name': name,
      if (description != null) 'description': description,
      'defaultCategories': defaultCategories,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusDepartment',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      'code': code,
      'name': name,
      if (description != null) 'description': description,
      'defaultCategories': defaultCategories,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusDepartment$organization extends _isc.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedCampusDepartment$organization();
}

class _CampusDepartmentImpl extends CampusDepartment {
  _CampusDepartmentImpl({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String code,
    required String name,
    String? description,
    required String defaultCategories,
    required bool isActive,
    required DateTime createdAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organization: organization,
         code: code,
         name: name,
         description: description,
         defaultCategories: defaultCategories,
         isActive: isActive,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CampusDepartment]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusDepartment copyWith({
    Object? id = _Undefined,
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusDepartment$organization(),
    String? code,
    String? name,
    Object? description = _Undefined,
    String? defaultCategories,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return CampusDepartment(
      id: id is int? ? id : this.id,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _isc.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      defaultCategories: defaultCategories ?? this.defaultCategories,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
