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
import '../campus_issues/campus_department.dart' as _if1e39dt;

abstract class OrganizationMember
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  OrganizationMember._({
    this.id,
    required this.organizationId,
    required this.authUserId,
    required this.role,
    this.departmentId,
    this.department,
    required this.joinedAt,
  });

  factory OrganizationMember({
    int? id,
    required int organizationId,
    required _isc.UuidValue authUserId,
    required String role,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime joinedAt,
  }) = _OrganizationMemberImpl;

  factory OrganizationMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return OrganizationMember(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      role: jsonSerialization['role'] as String,
      departmentId: jsonSerialization['departmentId'] as int?,
      department: jsonSerialization['department'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_if1e39dt.CampusDepartment>(
              jsonSerialization['department'],
            ),
      joinedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['joinedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int organizationId;

  _isc.UuidValue authUserId;

  String role;

  int? departmentId;

  _if1e39dt.CampusDepartment? department;

  DateTime joinedAt;

  /// Returns a shallow copy of this [OrganizationMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OrganizationMember copyWith({
    int? id,
    int? organizationId,
    _isc.UuidValue? authUserId,
    String? role,
    int? departmentId,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedOrganizationMember$department(),
    DateTime? joinedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OrganizationMember',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'authUserId': authUserId.toJson(),
      'role': role,
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJson(),
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OrganizationMember',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'authUserId': authUserId.toJson(),
      'role': role,
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJsonForProtocol(),
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedOrganizationMember$department extends _isc.UndefinedSentinel
    implements _if1e39dt.CampusDepartment {
  const _UndefinedOrganizationMember$department();
}

class _OrganizationMemberImpl extends OrganizationMember {
  _OrganizationMemberImpl({
    int? id,
    required int organizationId,
    required _isc.UuidValue authUserId,
    required String role,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime joinedAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         authUserId: authUserId,
         role: role,
         departmentId: departmentId,
         department: department,
         joinedAt: joinedAt,
       );

  /// Returns a shallow copy of this [OrganizationMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OrganizationMember copyWith({
    Object? id = _Undefined,
    int? organizationId,
    _isc.UuidValue? authUserId,
    String? role,
    Object? departmentId = _Undefined,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedOrganizationMember$department(),
    DateTime? joinedAt,
  }) {
    return OrganizationMember(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      authUserId: authUserId ?? this.authUserId,
      role: role ?? this.role,
      departmentId: departmentId is int? ? departmentId : this.departmentId,
      department: department is _isc.UndefinedSentinel
          ? this.department?.copyWith()
          : department,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
