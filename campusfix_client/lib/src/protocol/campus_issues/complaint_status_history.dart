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

abstract class ComplaintStatusHistory
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ComplaintStatusHistory._({
    this.id,
    required this.issueId,
    this.previousStatus,
    required this.newStatus,
    this.updatedBy,
    this.updatedByName,
    this.remarks,
    required this.changedAt,
  });

  factory ComplaintStatusHistory({
    int? id,
    required int issueId,
    String? previousStatus,
    required String newStatus,
    _isc.UuidValue? updatedBy,
    String? updatedByName,
    String? remarks,
    required DateTime changedAt,
  }) = _ComplaintStatusHistoryImpl;

  factory ComplaintStatusHistory.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ComplaintStatusHistory(
      id: jsonSerialization['id'] as int?,
      issueId: jsonSerialization['issueId'] as int,
      previousStatus: jsonSerialization['previousStatus'] as String?,
      newStatus: jsonSerialization['newStatus'] as String,
      updatedBy: jsonSerialization['updatedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['updatedBy'],
            ),
      updatedByName: jsonSerialization['updatedByName'] as String?,
      remarks: jsonSerialization['remarks'] as String?,
      changedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['changedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int issueId;

  String? previousStatus;

  String newStatus;

  _isc.UuidValue? updatedBy;

  String? updatedByName;

  String? remarks;

  DateTime changedAt;

  /// Returns a shallow copy of this [ComplaintStatusHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ComplaintStatusHistory copyWith({
    int? id,
    int? issueId,
    String? previousStatus,
    String? newStatus,
    _isc.UuidValue? updatedBy = const _isc.$UndefinedUuidValue(),
    String? updatedByName,
    String? remarks,
    DateTime? changedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ComplaintStatusHistory',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (previousStatus != null) 'previousStatus': previousStatus,
      'newStatus': newStatus,
      if (updatedBy != null) 'updatedBy': updatedBy?.toJson(),
      if (updatedByName != null) 'updatedByName': updatedByName,
      if (remarks != null) 'remarks': remarks,
      'changedAt': changedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ComplaintStatusHistory',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (previousStatus != null) 'previousStatus': previousStatus,
      'newStatus': newStatus,
      if (updatedBy != null) 'updatedBy': updatedBy?.toJson(),
      if (updatedByName != null) 'updatedByName': updatedByName,
      if (remarks != null) 'remarks': remarks,
      'changedAt': changedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ComplaintStatusHistoryImpl extends ComplaintStatusHistory {
  _ComplaintStatusHistoryImpl({
    int? id,
    required int issueId,
    String? previousStatus,
    required String newStatus,
    _isc.UuidValue? updatedBy,
    String? updatedByName,
    String? remarks,
    required DateTime changedAt,
  }) : super._(
         id: id,
         issueId: issueId,
         previousStatus: previousStatus,
         newStatus: newStatus,
         updatedBy: updatedBy,
         updatedByName: updatedByName,
         remarks: remarks,
         changedAt: changedAt,
       );

  /// Returns a shallow copy of this [ComplaintStatusHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ComplaintStatusHistory copyWith({
    Object? id = _Undefined,
    int? issueId,
    Object? previousStatus = _Undefined,
    String? newStatus,
    _isc.UuidValue? updatedBy = const _isc.$UndefinedUuidValue(),
    Object? updatedByName = _Undefined,
    Object? remarks = _Undefined,
    DateTime? changedAt,
  }) {
    return ComplaintStatusHistory(
      id: id is int? ? id : this.id,
      issueId: issueId ?? this.issueId,
      previousStatus: previousStatus is String?
          ? previousStatus
          : this.previousStatus,
      newStatus: newStatus ?? this.newStatus,
      updatedBy: updatedBy is _isc.UndefinedSentinel
          ? this.updatedBy
          : updatedBy,
      updatedByName: updatedByName is String?
          ? updatedByName
          : this.updatedByName,
      remarks: remarks is String? ? remarks : this.remarks,
      changedAt: changedAt ?? this.changedAt,
    );
  }
}
