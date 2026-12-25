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
import '../campus_issues/campus_department.dart' as _if1e39dt;
import '../organizations/organization.dart' as _imqecrcy;

abstract class CampusIssue
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusIssue._({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.createdAt,
    this.studentId,
    this.student,
    this.assignedAdminId,
    this.assignedAdmin,
    this.resolutionRemarks,
    this.updatedAt,
    this.resolvedAt,
    this.deletedAt,
    this.deletedBy,
    this.deletedByUser,
    this.priority,
    this.departmentId,
    this.department,
    this.firstResponseAt,
    this.responseDueAt,
    this.resolutionDueAt,
    this.slaBreached,
    this.escalatedAt,
    this.upvoteCount,
    this.satisfactionRating,
    this.feedbackComment,
    this.ratedAt,
    this.organizationId,
    this.organization,
  });

  factory CampusIssue({
    int? id,
    required String title,
    required String description,
    required String category,
    required String location,
    required String status,
    required DateTime createdAt,
    _isc.UuidValue? studentId,
    _iacc.AuthUser? student,
    _isc.UuidValue? assignedAdminId,
    _iacc.AuthUser? assignedAdmin,
    String? resolutionRemarks,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? deletedAt,
    _isc.UuidValue? deletedBy,
    _iacc.AuthUser? deletedByUser,
    String? priority,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    DateTime? firstResponseAt,
    DateTime? responseDueAt,
    DateTime? resolutionDueAt,
    bool? slaBreached,
    DateTime? escalatedAt,
    int? upvoteCount,
    int? satisfactionRating,
    String? feedbackComment,
    DateTime? ratedAt,
    int? organizationId,
    _imqecrcy.Organization? organization,
  }) = _CampusIssueImpl;

  factory CampusIssue.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssue(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      studentId: jsonSerialization['studentId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['studentId'],
            ),
      student: jsonSerialization['student'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['student'],
            ),
      assignedAdminId: jsonSerialization['assignedAdminId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['assignedAdminId'],
            ),
      assignedAdmin: jsonSerialization['assignedAdmin'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['assignedAdmin'],
            ),
      resolutionRemarks: jsonSerialization['resolutionRemarks'] as String?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['resolvedAt'],
            ),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
      deletedBy: jsonSerialization['deletedBy'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['deletedBy'],
            ),
      deletedByUser: jsonSerialization['deletedByUser'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['deletedByUser'],
            ),
      priority: jsonSerialization['priority'] as String?,
      departmentId: jsonSerialization['departmentId'] as int?,
      department: jsonSerialization['department'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_if1e39dt.CampusDepartment>(
              jsonSerialization['department'],
            ),
      firstResponseAt: jsonSerialization['firstResponseAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstResponseAt'],
            ),
      responseDueAt: jsonSerialization['responseDueAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['responseDueAt'],
            ),
      resolutionDueAt: jsonSerialization['resolutionDueAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['resolutionDueAt'],
            ),
      slaBreached: jsonSerialization['slaBreached'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['slaBreached']),
      escalatedAt: jsonSerialization['escalatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['escalatedAt'],
            ),
      upvoteCount: jsonSerialization['upvoteCount'] as int?,
      satisfactionRating: jsonSerialization['satisfactionRating'] as int?,
      feedbackComment: jsonSerialization['feedbackComment'] as String?,
      ratedAt: jsonSerialization['ratedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['ratedAt']),
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String description;

  String category;

  String location;

  String status;

  DateTime createdAt;

  _isc.UuidValue? studentId;

  _iacc.AuthUser? student;

  _isc.UuidValue? assignedAdminId;

  _iacc.AuthUser? assignedAdmin;

  String? resolutionRemarks;

  DateTime? updatedAt;

  DateTime? resolvedAt;

  DateTime? deletedAt;

  _isc.UuidValue? deletedBy;

  _iacc.AuthUser? deletedByUser;

  String? priority;

  int? departmentId;

  _if1e39dt.CampusDepartment? department;

  DateTime? firstResponseAt;

  DateTime? responseDueAt;

  DateTime? resolutionDueAt;

  bool? slaBreached;

  DateTime? escalatedAt;

  int? upvoteCount;

  int? satisfactionRating;

  String? feedbackComment;

  DateTime? ratedAt;

  int? organizationId;

  _imqecrcy.Organization? organization;

  /// Returns a shallow copy of this [CampusIssue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusIssue copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    DateTime? createdAt,
    _isc.UuidValue? studentId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? student = const _UndefinedCampusIssue$student(),
    _isc.UuidValue? assignedAdminId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? assignedAdmin = const _UndefinedCampusIssue$student(),
    String? resolutionRemarks,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedAt = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? deletedBy = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? deletedByUser = const _UndefinedCampusIssue$student(),
    String? priority,
    int? departmentId,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusIssue$department(),
    DateTime? firstResponseAt = const _isc.$UndefinedDateTime(),
    DateTime? responseDueAt = const _isc.$UndefinedDateTime(),
    DateTime? resolutionDueAt = const _isc.$UndefinedDateTime(),
    bool? slaBreached,
    DateTime? escalatedAt = const _isc.$UndefinedDateTime(),
    int? upvoteCount,
    int? satisfactionRating,
    String? feedbackComment,
    DateTime? ratedAt = const _isc.$UndefinedDateTime(),
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusIssue$organization(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusIssue',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (studentId != null) 'studentId': studentId?.toJson(),
      if (student != null) 'student': student?.toJson(),
      if (assignedAdminId != null) 'assignedAdminId': assignedAdminId?.toJson(),
      if (assignedAdmin != null) 'assignedAdmin': assignedAdmin?.toJson(),
      if (resolutionRemarks != null) 'resolutionRemarks': resolutionRemarks,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
      if (deletedBy != null) 'deletedBy': deletedBy?.toJson(),
      if (deletedByUser != null) 'deletedByUser': deletedByUser?.toJson(),
      if (priority != null) 'priority': priority,
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJson(),
      if (firstResponseAt != null) 'firstResponseAt': firstResponseAt?.toJson(),
      if (responseDueAt != null) 'responseDueAt': responseDueAt?.toJson(),
      if (resolutionDueAt != null) 'resolutionDueAt': resolutionDueAt?.toJson(),
      if (slaBreached != null) 'slaBreached': slaBreached,
      if (escalatedAt != null) 'escalatedAt': escalatedAt?.toJson(),
      if (upvoteCount != null) 'upvoteCount': upvoteCount,
      if (satisfactionRating != null) 'satisfactionRating': satisfactionRating,
      if (feedbackComment != null) 'feedbackComment': feedbackComment,
      if (ratedAt != null) 'ratedAt': ratedAt?.toJson(),
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusIssue',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (studentId != null) 'studentId': studentId?.toJson(),
      if (student != null) 'student': student?.toJson(),
      if (assignedAdminId != null) 'assignedAdminId': assignedAdminId?.toJson(),
      if (assignedAdmin != null) 'assignedAdmin': assignedAdmin?.toJson(),
      if (resolutionRemarks != null) 'resolutionRemarks': resolutionRemarks,
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
      if (deletedBy != null) 'deletedBy': deletedBy?.toJson(),
      if (deletedByUser != null) 'deletedByUser': deletedByUser?.toJson(),
      if (priority != null) 'priority': priority,
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJsonForProtocol(),
      if (firstResponseAt != null) 'firstResponseAt': firstResponseAt?.toJson(),
      if (responseDueAt != null) 'responseDueAt': responseDueAt?.toJson(),
      if (resolutionDueAt != null) 'resolutionDueAt': resolutionDueAt?.toJson(),
      if (slaBreached != null) 'slaBreached': slaBreached,
      if (escalatedAt != null) 'escalatedAt': escalatedAt?.toJson(),
      if (upvoteCount != null) 'upvoteCount': upvoteCount,
      if (satisfactionRating != null) 'satisfactionRating': satisfactionRating,
      if (feedbackComment != null) 'feedbackComment': feedbackComment,
      if (ratedAt != null) 'ratedAt': ratedAt?.toJson(),
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusIssue$student extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedCampusIssue$student();
}

class _UndefinedCampusIssue$department extends _isc.UndefinedSentinel
    implements _if1e39dt.CampusDepartment {
  const _UndefinedCampusIssue$department();
}

class _UndefinedCampusIssue$organization extends _isc.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedCampusIssue$organization();
}

class _CampusIssueImpl extends CampusIssue {
  _CampusIssueImpl({
    int? id,
    required String title,
    required String description,
    required String category,
    required String location,
    required String status,
    required DateTime createdAt,
    _isc.UuidValue? studentId,
    _iacc.AuthUser? student,
    _isc.UuidValue? assignedAdminId,
    _iacc.AuthUser? assignedAdmin,
    String? resolutionRemarks,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? deletedAt,
    _isc.UuidValue? deletedBy,
    _iacc.AuthUser? deletedByUser,
    String? priority,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    DateTime? firstResponseAt,
    DateTime? responseDueAt,
    DateTime? resolutionDueAt,
    bool? slaBreached,
    DateTime? escalatedAt,
    int? upvoteCount,
    int? satisfactionRating,
    String? feedbackComment,
    DateTime? ratedAt,
    int? organizationId,
    _imqecrcy.Organization? organization,
  }) : super._(
         id: id,
         title: title,
         description: description,
         category: category,
         location: location,
         status: status,
         createdAt: createdAt,
         studentId: studentId,
         student: student,
         assignedAdminId: assignedAdminId,
         assignedAdmin: assignedAdmin,
         resolutionRemarks: resolutionRemarks,
         updatedAt: updatedAt,
         resolvedAt: resolvedAt,
         deletedAt: deletedAt,
         deletedBy: deletedBy,
         deletedByUser: deletedByUser,
         priority: priority,
         departmentId: departmentId,
         department: department,
         firstResponseAt: firstResponseAt,
         responseDueAt: responseDueAt,
         resolutionDueAt: resolutionDueAt,
         slaBreached: slaBreached,
         escalatedAt: escalatedAt,
         upvoteCount: upvoteCount,
         satisfactionRating: satisfactionRating,
         feedbackComment: feedbackComment,
         ratedAt: ratedAt,
         organizationId: organizationId,
         organization: organization,
       );

  /// Returns a shallow copy of this [CampusIssue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusIssue copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    DateTime? createdAt,
    _isc.UuidValue? studentId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? student = const _UndefinedCampusIssue$student(),
    _isc.UuidValue? assignedAdminId = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? assignedAdmin = const _UndefinedCampusIssue$student(),
    Object? resolutionRemarks = _Undefined,
    DateTime? updatedAt = const _isc.$UndefinedDateTime(),
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    DateTime? deletedAt = const _isc.$UndefinedDateTime(),
    _isc.UuidValue? deletedBy = const _isc.$UndefinedUuidValue(),
    _iacc.AuthUser? deletedByUser = const _UndefinedCampusIssue$student(),
    Object? priority = _Undefined,
    Object? departmentId = _Undefined,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusIssue$department(),
    DateTime? firstResponseAt = const _isc.$UndefinedDateTime(),
    DateTime? responseDueAt = const _isc.$UndefinedDateTime(),
    DateTime? resolutionDueAt = const _isc.$UndefinedDateTime(),
    Object? slaBreached = _Undefined,
    DateTime? escalatedAt = const _isc.$UndefinedDateTime(),
    Object? upvoteCount = _Undefined,
    Object? satisfactionRating = _Undefined,
    Object? feedbackComment = _Undefined,
    DateTime? ratedAt = const _isc.$UndefinedDateTime(),
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusIssue$organization(),
  }) {
    return CampusIssue(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      studentId: studentId is _isc.UndefinedSentinel
          ? this.studentId
          : studentId,
      student: student is _isc.UndefinedSentinel
          ? this.student?.copyWith()
          : student,
      assignedAdminId: assignedAdminId is _isc.UndefinedSentinel
          ? this.assignedAdminId
          : assignedAdminId,
      assignedAdmin: assignedAdmin is _isc.UndefinedSentinel
          ? this.assignedAdmin?.copyWith()
          : assignedAdmin,
      resolutionRemarks: resolutionRemarks is String?
          ? resolutionRemarks
          : this.resolutionRemarks,
      updatedAt: updatedAt is _isc.UndefinedSentinel
          ? this.updatedAt
          : updatedAt,
      resolvedAt: resolvedAt is _isc.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      deletedAt: deletedAt is _isc.UndefinedSentinel
          ? this.deletedAt
          : deletedAt,
      deletedBy: deletedBy is _isc.UndefinedSentinel
          ? this.deletedBy
          : deletedBy,
      deletedByUser: deletedByUser is _isc.UndefinedSentinel
          ? this.deletedByUser?.copyWith()
          : deletedByUser,
      priority: priority is String? ? priority : this.priority,
      departmentId: departmentId is int? ? departmentId : this.departmentId,
      department: department is _isc.UndefinedSentinel
          ? this.department?.copyWith()
          : department,
      firstResponseAt: firstResponseAt is _isc.UndefinedSentinel
          ? this.firstResponseAt
          : firstResponseAt,
      responseDueAt: responseDueAt is _isc.UndefinedSentinel
          ? this.responseDueAt
          : responseDueAt,
      resolutionDueAt: resolutionDueAt is _isc.UndefinedSentinel
          ? this.resolutionDueAt
          : resolutionDueAt,
      slaBreached: slaBreached is bool? ? slaBreached : this.slaBreached,
      escalatedAt: escalatedAt is _isc.UndefinedSentinel
          ? this.escalatedAt
          : escalatedAt,
      upvoteCount: upvoteCount is int? ? upvoteCount : this.upvoteCount,
      satisfactionRating: satisfactionRating is int?
          ? satisfactionRating
          : this.satisfactionRating,
      feedbackComment: feedbackComment is String?
          ? feedbackComment
          : this.feedbackComment,
      ratedAt: ratedAt is _isc.UndefinedSentinel ? this.ratedAt : ratedAt,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _isc.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
    );
  }
}
