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

abstract class SlaPolicy
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SlaPolicy._({
    this.id,
    this.organizationId,
    this.organization,
    required this.category,
    required this.priority,
    required this.firstResponseMinutes,
    required this.resolutionMinutes,
    required this.escalateUnassignedMinutes,
    required this.updatedAt,
  });

  factory SlaPolicy({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
    required DateTime updatedAt,
  }) = _SlaPolicyImpl;

  factory SlaPolicy.fromJson(Map<String, dynamic> jsonSerialization) {
    return SlaPolicy(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
      category: jsonSerialization['category'] as String,
      priority: jsonSerialization['priority'] as String,
      firstResponseMinutes: jsonSerialization['firstResponseMinutes'] as int,
      resolutionMinutes: jsonSerialization['resolutionMinutes'] as int,
      escalateUnassignedMinutes:
          jsonSerialization['escalateUnassignedMinutes'] as int,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int? organizationId;

  _imqecrcy.Organization? organization;

  String category;

  String priority;

  int firstResponseMinutes;

  int resolutionMinutes;

  int escalateUnassignedMinutes;

  DateTime updatedAt;

  /// Returns a shallow copy of this [SlaPolicy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SlaPolicy copyWith({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedSlaPolicy$organization(),
    String? category,
    String? priority,
    int? firstResponseMinutes,
    int? resolutionMinutes,
    int? escalateUnassignedMinutes,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SlaPolicy',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
      'category': category,
      'priority': priority,
      'firstResponseMinutes': firstResponseMinutes,
      'resolutionMinutes': resolutionMinutes,
      'escalateUnassignedMinutes': escalateUnassignedMinutes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SlaPolicy',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      'category': category,
      'priority': priority,
      'firstResponseMinutes': firstResponseMinutes,
      'resolutionMinutes': resolutionMinutes,
      'escalateUnassignedMinutes': escalateUnassignedMinutes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedSlaPolicy$organization extends _isc.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedSlaPolicy$organization();
}

class _SlaPolicyImpl extends SlaPolicy {
  _SlaPolicyImpl({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organization: organization,
         category: category,
         priority: priority,
         firstResponseMinutes: firstResponseMinutes,
         resolutionMinutes: resolutionMinutes,
         escalateUnassignedMinutes: escalateUnassignedMinutes,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [SlaPolicy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SlaPolicy copyWith({
    Object? id = _Undefined,
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedSlaPolicy$organization(),
    String? category,
    String? priority,
    int? firstResponseMinutes,
    int? resolutionMinutes,
    int? escalateUnassignedMinutes,
    DateTime? updatedAt,
  }) {
    return SlaPolicy(
      id: id is int? ? id : this.id,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _isc.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      firstResponseMinutes: firstResponseMinutes ?? this.firstResponseMinutes,
      resolutionMinutes: resolutionMinutes ?? this.resolutionMinutes,
      escalateUnassignedMinutes:
          escalateUnassignedMinutes ?? this.escalateUnassignedMinutes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
