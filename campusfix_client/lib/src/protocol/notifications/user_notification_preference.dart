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

abstract class UserNotificationPreference
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserNotificationPreference._({
    this.id,
    required this.authUserId,
    required this.emailEnabled,
    required this.pushEnabled,
    required this.realtimeEnabled,
    required this.updatedAt,
  });

  factory UserNotificationPreference({
    int? id,
    required _isc.UuidValue authUserId,
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
    required DateTime updatedAt,
  }) = _UserNotificationPreferenceImpl;

  factory UserNotificationPreference.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UserNotificationPreference(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      emailEnabled: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['emailEnabled'],
      ),
      pushEnabled: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['pushEnabled'],
      ),
      realtimeEnabled: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['realtimeEnabled'],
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

  bool emailEnabled;

  bool pushEnabled;

  bool realtimeEnabled;

  DateTime updatedAt;

  /// Returns a shallow copy of this [UserNotificationPreference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserNotificationPreference copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? realtimeEnabled,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserNotificationPreference',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'emailEnabled': emailEnabled,
      'pushEnabled': pushEnabled,
      'realtimeEnabled': realtimeEnabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserNotificationPreference',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'emailEnabled': emailEnabled,
      'pushEnabled': pushEnabled,
      'realtimeEnabled': realtimeEnabled,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserNotificationPreferenceImpl extends UserNotificationPreference {
  _UserNotificationPreferenceImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         emailEnabled: emailEnabled,
         pushEnabled: pushEnabled,
         realtimeEnabled: realtimeEnabled,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [UserNotificationPreference]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserNotificationPreference copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? realtimeEnabled,
    DateTime? updatedAt,
  }) {
    return UserNotificationPreference(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      realtimeEnabled: realtimeEnabled ?? this.realtimeEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
