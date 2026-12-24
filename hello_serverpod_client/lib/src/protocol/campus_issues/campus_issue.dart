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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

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
          : _irfvbxxn.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['student'],
            ),
      assignedAdminId: jsonSerialization['assignedAdminId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['assignedAdminId'],
            ),
      assignedAdmin: jsonSerialization['assignedAdmin'] == null
          ? null
          : _irfvbxxn.Protocol().deserialize<_iacc.AuthUser>(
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
          : _irfvbxxn.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['deletedByUser'],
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
    );
  }
}
