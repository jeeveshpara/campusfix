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
import 'package:hello_serverpod_client/src/protocol/protocol.dart' as _irfvbxxn;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../campus_issues/campus_issue.dart' as _iyu5dlgq;
import '../campus_issues/complaint_status_history.dart' as _iutmmgcl;

abstract class CampusIssueDetail
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusIssueDetail._({
    required this.issue,
    required this.history,
    this.studentName,
    this.assignedAdminName,
  });

  factory CampusIssueDetail({
    required _iyu5dlgq.CampusIssue issue,
    required List<_iutmmgcl.ComplaintStatusHistory> history,
    String? studentName,
    String? assignedAdminName,
  }) = _CampusIssueDetailImpl;

  factory CampusIssueDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssueDetail(
      issue: _irfvbxxn.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
        jsonSerialization['issue'],
      ),
      history: _irfvbxxn.Protocol()
          .deserialize<List<_iutmmgcl.ComplaintStatusHistory>>(
            jsonSerialization['history'],
          ),
      studentName: jsonSerialization['studentName'] as String?,
      assignedAdminName: jsonSerialization['assignedAdminName'] as String?,
    );
  }

  _iyu5dlgq.CampusIssue issue;

  List<_iutmmgcl.ComplaintStatusHistory> history;

  String? studentName;

  String? assignedAdminName;

  /// Returns a shallow copy of this [CampusIssueDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusIssueDetail copyWith({
    _iyu5dlgq.CampusIssue? issue,
    List<_iutmmgcl.ComplaintStatusHistory>? history,
    String? studentName,
    String? assignedAdminName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusIssueDetail',
      'issue': issue.toJson(),
      'history': history.toJson(valueToJson: (v) => v.toJson()),
      if (studentName != null) 'studentName': studentName,
      if (assignedAdminName != null) 'assignedAdminName': assignedAdminName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusIssueDetail',
      'issue': issue.toJsonForProtocol(),
      'history': history.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (studentName != null) 'studentName': studentName,
      if (assignedAdminName != null) 'assignedAdminName': assignedAdminName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CampusIssueDetailImpl extends CampusIssueDetail {
  _CampusIssueDetailImpl({
    required _iyu5dlgq.CampusIssue issue,
    required List<_iutmmgcl.ComplaintStatusHistory> history,
    String? studentName,
    String? assignedAdminName,
  }) : super._(
         issue: issue,
         history: history,
         studentName: studentName,
         assignedAdminName: assignedAdminName,
       );

  /// Returns a shallow copy of this [CampusIssueDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusIssueDetail copyWith({
    _iyu5dlgq.CampusIssue? issue,
    List<_iutmmgcl.ComplaintStatusHistory>? history,
    Object? studentName = _Undefined,
    Object? assignedAdminName = _Undefined,
  }) {
    return CampusIssueDetail(
      issue: issue ?? this.issue.copyWith(),
      history: history ?? this.history.map((e0) => e0.copyWith()).toList(),
      studentName: studentName is String? ? studentName : this.studentName,
      assignedAdminName: assignedAdminName is String?
          ? assignedAdminName
          : this.assignedAdminName,
    );
  }
}
