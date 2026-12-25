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

abstract class CampusUserProfile
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusUserProfile._({
    required this.authUserId,
    this.fullName,
    this.email,
    required this.role,
    required this.createdAt,
    required this.isBlocked,
    this.departmentId,
    this.departmentName,
    this.organizationId,
    this.organizationName,
    this.organizationSlug,
  });

  factory CampusUserProfile({
    required _isc.UuidValue authUserId,
    String? fullName,
    String? email,
    required String role,
    required DateTime createdAt,
    required bool isBlocked,
    int? departmentId,
    String? departmentName,
    int? organizationId,
    String? organizationName,
    String? organizationSlug,
  }) = _CampusUserProfileImpl;

  factory CampusUserProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusUserProfile(
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      fullName: jsonSerialization['fullName'] as String?,
      email: jsonSerialization['email'] as String?,
      role: jsonSerialization['role'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      isBlocked: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isBlocked'],
      ),
      departmentId: jsonSerialization['departmentId'] as int?,
      departmentName: jsonSerialization['departmentName'] as String?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organizationName: jsonSerialization['organizationName'] as String?,
      organizationSlug: jsonSerialization['organizationSlug'] as String?,
    );
  }

  _isc.UuidValue authUserId;

  String? fullName;

  String? email;

  String role;

  DateTime createdAt;

  bool isBlocked;

  int? departmentId;

  String? departmentName;

  int? organizationId;

  String? organizationName;

  String? organizationSlug;

  /// Returns a shallow copy of this [CampusUserProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusUserProfile copyWith({
    _isc.UuidValue? authUserId,
    String? fullName,
    String? email,
    String? role,
    DateTime? createdAt,
    bool? isBlocked,
    int? departmentId,
    String? departmentName,
    int? organizationId,
    String? organizationName,
    String? organizationSlug,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusUserProfile',
      'authUserId': authUserId.toJson(),
      if (fullName != null) 'fullName': fullName,
      if (email != null) 'email': email,
      'role': role,
      'createdAt': createdAt.toJson(),
      'isBlocked': isBlocked,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentName != null) 'departmentName': departmentName,
      if (organizationId != null) 'organizationId': organizationId,
      if (organizationName != null) 'organizationName': organizationName,
      if (organizationSlug != null) 'organizationSlug': organizationSlug,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusUserProfile',
      'authUserId': authUserId.toJson(),
      if (fullName != null) 'fullName': fullName,
      if (email != null) 'email': email,
      'role': role,
      'createdAt': createdAt.toJson(),
      'isBlocked': isBlocked,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentName != null) 'departmentName': departmentName,
      if (organizationId != null) 'organizationId': organizationId,
      if (organizationName != null) 'organizationName': organizationName,
      if (organizationSlug != null) 'organizationSlug': organizationSlug,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CampusUserProfileImpl extends CampusUserProfile {
  _CampusUserProfileImpl({
    required _isc.UuidValue authUserId,
    String? fullName,
    String? email,
    required String role,
    required DateTime createdAt,
    required bool isBlocked,
    int? departmentId,
    String? departmentName,
    int? organizationId,
    String? organizationName,
    String? organizationSlug,
  }) : super._(
         authUserId: authUserId,
         fullName: fullName,
         email: email,
         role: role,
         createdAt: createdAt,
         isBlocked: isBlocked,
         departmentId: departmentId,
         departmentName: departmentName,
         organizationId: organizationId,
         organizationName: organizationName,
         organizationSlug: organizationSlug,
       );

  /// Returns a shallow copy of this [CampusUserProfile]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusUserProfile copyWith({
    _isc.UuidValue? authUserId,
    Object? fullName = _Undefined,
    Object? email = _Undefined,
    String? role,
    DateTime? createdAt,
    bool? isBlocked,
    Object? departmentId = _Undefined,
    Object? departmentName = _Undefined,
    Object? organizationId = _Undefined,
    Object? organizationName = _Undefined,
    Object? organizationSlug = _Undefined,
  }) {
    return CampusUserProfile(
      authUserId: authUserId ?? this.authUserId,
      fullName: fullName is String? ? fullName : this.fullName,
      email: email is String? ? email : this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isBlocked: isBlocked ?? this.isBlocked,
      departmentId: departmentId is int? ? departmentId : this.departmentId,
      departmentName: departmentName is String?
          ? departmentName
          : this.departmentName,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organizationName: organizationName is String?
          ? organizationName
          : this.organizationName,
      organizationSlug: organizationSlug is String?
          ? organizationSlug
          : this.organizationSlug,
    );
  }
}
