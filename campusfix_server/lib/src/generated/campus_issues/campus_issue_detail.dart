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
import 'package:campusfix_server/src/generated/protocol.dart' as _ihd7ouaa;
import 'package:serverpod/serverpod.dart' as _is;
import '../campus_issues/campus_issue.dart' as _iyu5dlgq;
import '../campus_issues/complaint_status_history.dart' as _iutmmgcl;
import '../campus_issues/issue_attachment.dart' as _i1awbgxa;

abstract class CampusIssueDetail
    implements _is.SerializableModel, _is.ProtocolSerialization {
  CampusIssueDetail._({
    required this.issue,
    required this.history,
    this.studentName,
    this.assignedAdminName,
    this.departmentName,
    this.hasUserUpvoted,
    this.attachments,
  });

  factory CampusIssueDetail({
    required _iyu5dlgq.CampusIssue issue,
    required List<_iutmmgcl.ComplaintStatusHistory> history,
    String? studentName,
    String? assignedAdminName,
    String? departmentName,
    bool? hasUserUpvoted,
    List<_i1awbgxa.IssueAttachment>? attachments,
  }) = _CampusIssueDetailImpl;

  factory CampusIssueDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssueDetail(
      issue: _ihd7ouaa.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
        jsonSerialization['issue'],
      ),
      history: _ihd7ouaa.Protocol()
          .deserialize<List<_iutmmgcl.ComplaintStatusHistory>>(
            jsonSerialization['history'],
          ),
      studentName: jsonSerialization['studentName'] as String?,
      assignedAdminName: jsonSerialization['assignedAdminName'] as String?,
      departmentName: jsonSerialization['departmentName'] as String?,
      hasUserUpvoted: jsonSerialization['hasUserUpvoted'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['hasUserUpvoted']),
      attachments: jsonSerialization['attachments'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<List<_i1awbgxa.IssueAttachment>>(
              jsonSerialization['attachments'],
            ),
    );
  }

  _iyu5dlgq.CampusIssue issue;

  List<_iutmmgcl.ComplaintStatusHistory> history;

  String? studentName;

  String? assignedAdminName;

  String? departmentName;

  bool? hasUserUpvoted;

  List<_i1awbgxa.IssueAttachment>? attachments;

  /// Returns a shallow copy of this [CampusIssueDetail]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CampusIssueDetail copyWith({
    _iyu5dlgq.CampusIssue? issue,
    List<_iutmmgcl.ComplaintStatusHistory>? history,
    String? studentName,
    String? assignedAdminName,
    String? departmentName,
    bool? hasUserUpvoted,
    List<_i1awbgxa.IssueAttachment>? attachments =
        const _is.$UndefinedList<_i1awbgxa.IssueAttachment>(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusIssueDetail',
      'issue': issue.toJson(),
      'history': history.toJson(valueToJson: (v) => v.toJson()),
      if (studentName != null) 'studentName': studentName,
      if (assignedAdminName != null) 'assignedAdminName': assignedAdminName,
      if (departmentName != null) 'departmentName': departmentName,
      if (hasUserUpvoted != null) 'hasUserUpvoted': hasUserUpvoted,
      if (attachments != null)
        'attachments': attachments?.toJson(valueToJson: (v) => v.toJson()),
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
      if (departmentName != null) 'departmentName': departmentName,
      if (hasUserUpvoted != null) 'hasUserUpvoted': hasUserUpvoted,
      if (attachments != null)
        'attachments': attachments?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CampusIssueDetailImpl extends CampusIssueDetail {
  _CampusIssueDetailImpl({
    required _iyu5dlgq.CampusIssue issue,
    required List<_iutmmgcl.ComplaintStatusHistory> history,
    String? studentName,
    String? assignedAdminName,
    String? departmentName,
    bool? hasUserUpvoted,
    List<_i1awbgxa.IssueAttachment>? attachments,
  }) : super._(
         issue: issue,
         history: history,
         studentName: studentName,
         assignedAdminName: assignedAdminName,
         departmentName: departmentName,
         hasUserUpvoted: hasUserUpvoted,
         attachments: attachments,
       );

  /// Returns a shallow copy of this [CampusIssueDetail]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CampusIssueDetail copyWith({
    _iyu5dlgq.CampusIssue? issue,
    List<_iutmmgcl.ComplaintStatusHistory>? history,
    Object? studentName = _Undefined,
    Object? assignedAdminName = _Undefined,
    Object? departmentName = _Undefined,
    Object? hasUserUpvoted = _Undefined,
    List<_i1awbgxa.IssueAttachment>? attachments =
        const _is.$UndefinedList<_i1awbgxa.IssueAttachment>(),
  }) {
    return CampusIssueDetail(
      issue: issue ?? this.issue.copyWith(),
      history: history ?? this.history.map((e0) => e0.copyWith()).toList(),
      studentName: studentName is String? ? studentName : this.studentName,
      assignedAdminName: assignedAdminName is String?
          ? assignedAdminName
          : this.assignedAdminName,
      departmentName: departmentName is String?
          ? departmentName
          : this.departmentName,
      hasUserUpvoted: hasUserUpvoted is bool?
          ? hasUserUpvoted
          : this.hasUserUpvoted,
      attachments: attachments is _is.UndefinedSentinel
          ? this.attachments?.map((e0) => e0.copyWith()).toList()
          : attachments,
    );
  }
}
