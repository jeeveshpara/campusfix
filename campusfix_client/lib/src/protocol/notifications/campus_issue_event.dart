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
import '../campus_issues/campus_issue.dart' as _iyu5dlgq;

abstract class CampusIssueEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusIssueEvent._({
    required this.eventType,
    required this.issue,
    required this.summary,
    this.actorUserId,
    this.actorDisplayName,
    required this.timestamp,
  });

  factory CampusIssueEvent({
    required String eventType,
    required _iyu5dlgq.CampusIssue issue,
    required String summary,
    _isc.UuidValue? actorUserId,
    String? actorDisplayName,
    required DateTime timestamp,
  }) = _CampusIssueEventImpl;

  factory CampusIssueEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssueEvent(
      eventType: jsonSerialization['eventType'] as String,
      issue: _iwem53fa.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
        jsonSerialization['issue'],
      ),
      summary: jsonSerialization['summary'] as String,
      actorUserId: jsonSerialization['actorUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['actorUserId'],
            ),
      actorDisplayName: jsonSerialization['actorDisplayName'] as String?,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  String eventType;

  _iyu5dlgq.CampusIssue issue;

  String summary;

  _isc.UuidValue? actorUserId;

  String? actorDisplayName;

  DateTime timestamp;

  /// Returns a shallow copy of this [CampusIssueEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusIssueEvent copyWith({
    String? eventType,
    _iyu5dlgq.CampusIssue? issue,
    String? summary,
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    String? actorDisplayName,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusIssueEvent',
      'eventType': eventType,
      'issue': issue.toJson(),
      'summary': summary,
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actorDisplayName != null) 'actorDisplayName': actorDisplayName,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusIssueEvent',
      'eventType': eventType,
      'issue': issue.toJsonForProtocol(),
      'summary': summary,
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actorDisplayName != null) 'actorDisplayName': actorDisplayName,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CampusIssueEventImpl extends CampusIssueEvent {
  _CampusIssueEventImpl({
    required String eventType,
    required _iyu5dlgq.CampusIssue issue,
    required String summary,
    _isc.UuidValue? actorUserId,
    String? actorDisplayName,
    required DateTime timestamp,
  }) : super._(
         eventType: eventType,
         issue: issue,
         summary: summary,
         actorUserId: actorUserId,
         actorDisplayName: actorDisplayName,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [CampusIssueEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusIssueEvent copyWith({
    String? eventType,
    _iyu5dlgq.CampusIssue? issue,
    String? summary,
    _isc.UuidValue? actorUserId = const _isc.$UndefinedUuidValue(),
    Object? actorDisplayName = _Undefined,
    DateTime? timestamp,
  }) {
    return CampusIssueEvent(
      eventType: eventType ?? this.eventType,
      issue: issue ?? this.issue.copyWith(),
      summary: summary ?? this.summary,
      actorUserId: actorUserId is _isc.UndefinedSentinel
          ? this.actorUserId
          : actorUserId,
      actorDisplayName: actorDisplayName is String?
          ? actorDisplayName
          : this.actorDisplayName,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
