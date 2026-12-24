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
  });

  factory CampusUserProfile({
    required _isc.UuidValue authUserId,
    String? fullName,
    String? email,
    required String role,
    required DateTime createdAt,
    required bool isBlocked,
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
    );
  }

  _isc.UuidValue authUserId;

  String? fullName;

  String? email;

  String role;

  DateTime createdAt;

  bool isBlocked;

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
  }) : super._(
         authUserId: authUserId,
         fullName: fullName,
         email: email,
         role: role,
         createdAt: createdAt,
         isBlocked: isBlocked,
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
  }) {
    return CampusUserProfile(
      authUserId: authUserId ?? this.authUserId,
      fullName: fullName is String? ? fullName : this.fullName,
      email: email is String? ? email : this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
