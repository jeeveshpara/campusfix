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
import '../organizations/organization.dart' as _imqecrcy;

abstract class RoleAuditLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoleAuditLog._({
    this.id,
    this.organizationId,
    this.organization,
    this.actorUserId,
    this.actor,
    required this.actorDisplayName,
    this.targetUserId,
    this.target,
    required this.targetDisplayName,
    required this.action,
    this.previousValue,
    this.newValue,
    this.reason,
    required this.createdAt,
  });

  factory RoleAuditLog({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    _isc.UuidValue? actorUserId,
    _iacc.AuthUser? actor,
    required String actorDisplayName,
    _isc.UuidValue? targetUserId,
    _iacc.AuthUser? target,
    required String targetDisplayName,
    required String action,
    String? previousValue,
    String? newValue,
    String? reason,
    required DateTime createdAt,
  }) = _RoleAuditLogImpl;

  factory RoleAuditLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoleAuditLog(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
      actorUserId: jsonSerialization['actorUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['actorUserId'],
            ),
      actor: jsonSerialization['actor'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['actor'],
            ),
      actorDisplayName: jsonSerialization['actorDisplayName'] as String,
      targetUserId: jsonSerialization['targetUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['targetUserId'],
            ),
      target: jsonSerialization['target'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['target'],
            ),
      targetDisplayName: jsonSerialization['targetDisplayName'] as String,
      action: jsonSerialization['action'] as String,
      previousValue: jsonSerialization['previousValue'] as String?,
      newValue: jsonSerialization['newValue'] as String?,
      reason: jsonSerialization['reason'] as String?,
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

  _isc.UuidValue? actorUserId;

  _iacc.AuthUser? actor;

  String actorDisplayName;

  _isc.UuidValue? targetUserId;

  _iacc.AuthUser? target;

  String targetDisplayName;

  String action;

  String? previousValue;

  String? newValue;

  String? reason;

  DateTime createdAt;

  /// Returns a shallow copy of this [RoleAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoleAuditLog copyWith({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedRoleAuditLog$organization(),
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? actor = const _UndefinedRoleAuditLog$actor(),
    String? actorDisplayName,
    _isc.UuidValue? targetUserId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? target = const _UndefinedRoleAuditLog$actor(),
    String? targetDisplayName,
    String? action,
    String? previousValue,
    String? newValue,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoleAuditLog',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actor != null) 'actor': actor?.toJson(),
      'actorDisplayName': actorDisplayName,
      if (targetUserId != null) 'targetUserId': targetUserId?.toJson(),
      if (target != null) 'target': target?.toJson(),
      'targetDisplayName': targetDisplayName,
      'action': action,
      if (previousValue != null) 'previousValue': previousValue,
      if (newValue != null) 'newValue': newValue,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoleAuditLog',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actor != null) 'actor': actor?.toJson(),
      'actorDisplayName': actorDisplayName,
      if (targetUserId != null) 'targetUserId': targetUserId?.toJson(),
      if (target != null) 'target': target?.toJson(),
      'targetDisplayName': targetDisplayName,
      'action': action,
      if (previousValue != null) 'previousValue': previousValue,
      if (newValue != null) 'newValue': newValue,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoleAuditLog$organization extends _isc.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedRoleAuditLog$organization();
}

class _UndefinedRoleAuditLog$actor extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedRoleAuditLog$actor();
}

class _RoleAuditLogImpl extends RoleAuditLog {
  _RoleAuditLogImpl({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    _isc.UuidValue? actorUserId,
    _iacc.AuthUser? actor,
    required String actorDisplayName,
    _isc.UuidValue? targetUserId,
    _iacc.AuthUser? target,
    required String targetDisplayName,
    required String action,
    String? previousValue,
    String? newValue,
    String? reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organization: organization,
         actorUserId: actorUserId,
         actor: actor,
         actorDisplayName: actorDisplayName,
         targetUserId: targetUserId,
         target: target,
         targetDisplayName: targetDisplayName,
         action: action,
         previousValue: previousValue,
         newValue: newValue,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RoleAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoleAuditLog copyWith({
    Object? id = _Undefined,
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedRoleAuditLog$organization(),
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? actor = const _UndefinedRoleAuditLog$actor(),
    String? actorDisplayName,
    _isc.UuidValue? targetUserId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? target = const _UndefinedRoleAuditLog$actor(),
    String? targetDisplayName,
    String? action,
    Object? previousValue = _Undefined,
    Object? newValue = _Undefined,
    Object? reason = _Undefined,
    DateTime? createdAt,
  }) {
    return RoleAuditLog(
      id: id is int? ? id : this.id,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _isc.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      actorUserId: actorUserId is _isc.UndefinedSentinel
          ? this.actorUserId
          : actorUserId,
      actor: actor is _isc.UndefinedSentinel ? this.actor?.copyWith() : actor,
      actorDisplayName: actorDisplayName ?? this.actorDisplayName,
      targetUserId: targetUserId is _isc.UndefinedSentinel
          ? this.targetUserId
          : targetUserId,
      target: target is _isc.UndefinedSentinel
          ? this.target?.copyWith()
          : target,
      targetDisplayName: targetDisplayName ?? this.targetDisplayName,
      action: action ?? this.action,
      previousValue: previousValue is String?
          ? previousValue
          : this.previousValue,
      newValue: newValue is String? ? newValue : this.newValue,
      reason: reason is String? ? reason : this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
