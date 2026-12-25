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

abstract class UserDeviceToken
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserDeviceToken._({
    this.id,
    required this.authUserId,
    required this.fcmToken,
    required this.platform,
    this.deviceLabel,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDeviceToken({
    int? id,
    required _isc.UuidValue authUserId,
    required String fcmToken,
    required String platform,
    String? deviceLabel,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserDeviceTokenImpl;

  factory UserDeviceToken.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserDeviceToken(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      fcmToken: jsonSerialization['fcmToken'] as String,
      platform: jsonSerialization['platform'] as String,
      deviceLabel: jsonSerialization['deviceLabel'] as String?,
      isActive: _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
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

  String fcmToken;

  String platform;

  String? deviceLabel;

  bool isActive;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [UserDeviceToken]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserDeviceToken copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    String? fcmToken,
    String? platform,
    String? deviceLabel,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserDeviceToken',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'fcmToken': fcmToken,
      'platform': platform,
      if (deviceLabel != null) 'deviceLabel': deviceLabel,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserDeviceToken',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'fcmToken': fcmToken,
      'platform': platform,
      if (deviceLabel != null) 'deviceLabel': deviceLabel,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserDeviceTokenImpl extends UserDeviceToken {
  _UserDeviceTokenImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required String fcmToken,
    required String platform,
    String? deviceLabel,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         fcmToken: fcmToken,
         platform: platform,
         deviceLabel: deviceLabel,
         isActive: isActive,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [UserDeviceToken]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserDeviceToken copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    String? fcmToken,
    String? platform,
    Object? deviceLabel = _Undefined,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserDeviceToken(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      fcmToken: fcmToken ?? this.fcmToken,
      platform: platform ?? this.platform,
      deviceLabel: deviceLabel is String? ? deviceLabel : this.deviceLabel,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
