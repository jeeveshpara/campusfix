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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../campus_issues/campus_department.dart' as _if1e39dt;

abstract class CampusUserMetadata
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusUserMetadata._({
    this.id,
    required this.authUserId,
    this.authUser,
    this.departmentId,
    this.department,
    required this.updatedAt,
  });

  factory CampusUserMetadata({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime updatedAt,
  }) = _CampusUserMetadataImpl;

  factory CampusUserMetadata.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusUserMetadata(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['authUser'],
            ),
      departmentId: jsonSerialization['departmentId'] as int?,
      department: jsonSerialization['department'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_if1e39dt.CampusDepartment>(
              jsonSerialization['department'],
            ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  _iacc.AuthUser? authUser;

  int? departmentId;

  _if1e39dt.CampusDepartment? department;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CampusUserMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusUserMetadata copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedCampusUserMetadata$authUser(),
    int? departmentId,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusUserMetadata$department(),
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusUserMetadata',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusUserMetadata',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJsonForProtocol(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusUserMetadata$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedCampusUserMetadata$authUser();
}

class _UndefinedCampusUserMetadata$department extends _isc.UndefinedSentinel
    implements _if1e39dt.CampusDepartment {
  const _UndefinedCampusUserMetadata$department();
}

class _CampusUserMetadataImpl extends CampusUserMetadata {
  _CampusUserMetadataImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         departmentId: departmentId,
         department: department,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CampusUserMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusUserMetadata copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedCampusUserMetadata$authUser(),
    Object? departmentId = _Undefined,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusUserMetadata$department(),
    DateTime? updatedAt,
  }) {
    return CampusUserMetadata(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _isc.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      departmentId: departmentId is int? ? departmentId : this.departmentId,
      department: department is _isc.UndefinedSentinel
          ? this.department?.copyWith()
          : department,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
