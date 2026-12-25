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

abstract class AdminIssueRow
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdminIssueRow._({
    required this.issue,
    this.studentDisplayName,
    this.assignedAdminName,
    this.departmentName,
  });

  factory AdminIssueRow({
    required _iyu5dlgq.CampusIssue issue,
    String? studentDisplayName,
    String? assignedAdminName,
    String? departmentName,
  }) = _AdminIssueRowImpl;

  factory AdminIssueRow.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminIssueRow(
      issue: _iwem53fa.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
        jsonSerialization['issue'],
      ),
      studentDisplayName: jsonSerialization['studentDisplayName'] as String?,
      assignedAdminName: jsonSerialization['assignedAdminName'] as String?,
      departmentName: jsonSerialization['departmentName'] as String?,
    );
  }

  _iyu5dlgq.CampusIssue issue;

  String? studentDisplayName;

  String? assignedAdminName;

  String? departmentName;

  /// Returns a shallow copy of this [AdminIssueRow]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdminIssueRow copyWith({
    _iyu5dlgq.CampusIssue? issue,
    String? studentDisplayName,
    String? assignedAdminName,
    String? departmentName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminIssueRow',
      'issue': issue.toJson(),
      if (studentDisplayName != null) 'studentDisplayName': studentDisplayName,
      if (assignedAdminName != null) 'assignedAdminName': assignedAdminName,
      if (departmentName != null) 'departmentName': departmentName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminIssueRow',
      'issue': issue.toJsonForProtocol(),
      if (studentDisplayName != null) 'studentDisplayName': studentDisplayName,
      if (assignedAdminName != null) 'assignedAdminName': assignedAdminName,
      if (departmentName != null) 'departmentName': departmentName,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminIssueRowImpl extends AdminIssueRow {
  _AdminIssueRowImpl({
    required _iyu5dlgq.CampusIssue issue,
    String? studentDisplayName,
    String? assignedAdminName,
    String? departmentName,
  }) : super._(
         issue: issue,
         studentDisplayName: studentDisplayName,
         assignedAdminName: assignedAdminName,
         departmentName: departmentName,
       );

  /// Returns a shallow copy of this [AdminIssueRow]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdminIssueRow copyWith({
    _iyu5dlgq.CampusIssue? issue,
    Object? studentDisplayName = _Undefined,
    Object? assignedAdminName = _Undefined,
    Object? departmentName = _Undefined,
  }) {
    return AdminIssueRow(
      issue: issue ?? this.issue.copyWith(),
      studentDisplayName: studentDisplayName is String?
          ? studentDisplayName
          : this.studentDisplayName,
      assignedAdminName: assignedAdminName is String?
          ? assignedAdminName
          : this.assignedAdminName,
      departmentName: departmentName is String?
          ? departmentName
          : this.departmentName,
    );
  }
}
