/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:hello_serverpod_server/src/generated/protocol.dart'
    as _ihk6okpt;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;

abstract class CampusIssue
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    _is.UuidValue? studentId,
    _iacs.AuthUser? student,
    _is.UuidValue? assignedAdminId,
    _iacs.AuthUser? assignedAdmin,
    String? resolutionRemarks,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? deletedAt,
    _is.UuidValue? deletedBy,
    _iacs.AuthUser? deletedByUser,
  }) = _CampusIssueImpl;

  factory CampusIssue.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssue(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      studentId: jsonSerialization['studentId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['studentId']),
      student: jsonSerialization['student'] == null
          ? null
          : _ihk6okpt.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['student'],
            ),
      assignedAdminId: jsonSerialization['assignedAdminId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['assignedAdminId'],
            ),
      assignedAdmin: jsonSerialization['assignedAdmin'] == null
          ? null
          : _ihk6okpt.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['assignedAdmin'],
            ),
      resolutionRemarks: jsonSerialization['resolutionRemarks'] as String?,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['resolvedAt']),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
      deletedBy: jsonSerialization['deletedBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['deletedBy']),
      deletedByUser: jsonSerialization['deletedByUser'] == null
          ? null
          : _ihk6okpt.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['deletedByUser'],
            ),
    );
  }

  static final t = CampusIssueTable();

  static const db = CampusIssueRepository._();

  @override
  int? id;

  String title;

  String description;

  String category;

  String location;

  String status;

  DateTime createdAt;

  _is.UuidValue? studentId;

  _iacs.AuthUser? student;

  _is.UuidValue? assignedAdminId;

  _iacs.AuthUser? assignedAdmin;

  String? resolutionRemarks;

  DateTime? updatedAt;

  DateTime? resolvedAt;

  DateTime? deletedAt;

  _is.UuidValue? deletedBy;

  _iacs.AuthUser? deletedByUser;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CampusIssue]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CampusIssue copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    DateTime? createdAt,
    _is.UuidValue? studentId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? student = const _UndefinedCampusIssue$student(),
    _is.UuidValue? assignedAdminId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? assignedAdmin = const _UndefinedCampusIssue$student(),
    String? resolutionRemarks,
    DateTime? updatedAt = const _is.$UndefinedDateTime(),
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? deletedAt = const _is.$UndefinedDateTime(),
    _is.UuidValue? deletedBy = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? deletedByUser = const _UndefinedCampusIssue$student(),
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

  static CampusIssueInclude include({
    _iacs.AuthUserInclude? student,
    _iacs.AuthUserInclude? assignedAdmin,
    _iacs.AuthUserInclude? deletedByUser,
  }) {
    return CampusIssueInclude._(
      student: student,
      assignedAdmin: assignedAdmin,
      deletedByUser: deletedByUser,
    );
  }

  static CampusIssueIncludeList includeList({
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    CampusIssueInclude? include,
  }) {
    return CampusIssueIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusIssue$student extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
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
    _is.UuidValue? studentId,
    _iacs.AuthUser? student,
    _is.UuidValue? assignedAdminId,
    _iacs.AuthUser? assignedAdmin,
    String? resolutionRemarks,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? deletedAt,
    _is.UuidValue? deletedBy,
    _iacs.AuthUser? deletedByUser,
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
  @_is.useResult
  @override
  CampusIssue copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    DateTime? createdAt,
    _is.UuidValue? studentId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? student = const _UndefinedCampusIssue$student(),
    _is.UuidValue? assignedAdminId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? assignedAdmin = const _UndefinedCampusIssue$student(),
    Object? resolutionRemarks = _Undefined,
    DateTime? updatedAt = const _is.$UndefinedDateTime(),
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? deletedAt = const _is.$UndefinedDateTime(),
    _is.UuidValue? deletedBy = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? deletedByUser = const _UndefinedCampusIssue$student(),
  }) {
    return CampusIssue(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      studentId: studentId is _is.UndefinedSentinel
          ? this.studentId
          : studentId,
      student: student is _is.UndefinedSentinel
          ? this.student?.copyWith()
          : student,
      assignedAdminId: assignedAdminId is _is.UndefinedSentinel
          ? this.assignedAdminId
          : assignedAdminId,
      assignedAdmin: assignedAdmin is _is.UndefinedSentinel
          ? this.assignedAdmin?.copyWith()
          : assignedAdmin,
      resolutionRemarks: resolutionRemarks is String?
          ? resolutionRemarks
          : this.resolutionRemarks,
      updatedAt: updatedAt is _is.UndefinedSentinel
          ? this.updatedAt
          : updatedAt,
      resolvedAt: resolvedAt is _is.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      deletedAt: deletedAt is _is.UndefinedSentinel
          ? this.deletedAt
          : deletedAt,
      deletedBy: deletedBy is _is.UndefinedSentinel
          ? this.deletedBy
          : deletedBy,
      deletedByUser: deletedByUser is _is.UndefinedSentinel
          ? this.deletedByUser?.copyWith()
          : deletedByUser,
    );
  }
}

class CampusIssueUpdateTable extends _is.UpdateTable<CampusIssueTable> {
  CampusIssueUpdateTable(super.table);

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> category(String value) => _is.ColumnValue(
    table.category,
    value,
  );

  _is.ColumnValue<String, String> location(String value) => _is.ColumnValue(
    table.location,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> studentId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.studentId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> assignedAdminId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.assignedAdminId,
    value,
  );

  _is.ColumnValue<String, String> resolutionRemarks(String? value) =>
      _is.ColumnValue(
        table.resolutionRemarks,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> resolvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.resolvedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> deletedAt(DateTime? value) =>
      _is.ColumnValue(
        table.deletedAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> deletedBy(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.deletedBy,
    value,
  );
}

class CampusIssueTable extends _is.Table<int?> {
  CampusIssueTable({super.tableRelation}) : super(tableName: 'campus_issue') {
    updateTable = CampusIssueUpdateTable(this);
    title = _is.ColumnString(
      'title',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    category = _is.ColumnString(
      'category',
      this,
    );
    location = _is.ColumnString(
      'location',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    studentId = _is.ColumnUuid(
      'studentId',
      this,
    );
    assignedAdminId = _is.ColumnUuid(
      'assignedAdminId',
      this,
    );
    resolutionRemarks = _is.ColumnString(
      'resolutionRemarks',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
    resolvedAt = _is.ColumnDateTime(
      'resolvedAt',
      this,
    );
    deletedAt = _is.ColumnDateTime(
      'deletedAt',
      this,
    );
    deletedBy = _is.ColumnUuid(
      'deletedBy',
      this,
    );
  }

  late final CampusIssueUpdateTable updateTable;

  late final _is.ColumnString title;

  late final _is.ColumnString description;

  late final _is.ColumnString category;

  late final _is.ColumnString location;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnUuid studentId;

  _iacs.AuthUserTable? _student;

  late final _is.ColumnUuid assignedAdminId;

  _iacs.AuthUserTable? _assignedAdmin;

  late final _is.ColumnString resolutionRemarks;

  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnDateTime resolvedAt;

  late final _is.ColumnDateTime deletedAt;

  late final _is.ColumnUuid deletedBy;

  _iacs.AuthUserTable? _deletedByUser;

  _iacs.AuthUserTable get student {
    if (_student != null) return _student!;
    _student = _is.createRelationTable(
      relationFieldName: 'student',
      field: CampusIssue.t.studentId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _student!;
  }

  _iacs.AuthUserTable get assignedAdmin {
    if (_assignedAdmin != null) return _assignedAdmin!;
    _assignedAdmin = _is.createRelationTable(
      relationFieldName: 'assignedAdmin',
      field: CampusIssue.t.assignedAdminId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _assignedAdmin!;
  }

  _iacs.AuthUserTable get deletedByUser {
    if (_deletedByUser != null) return _deletedByUser!;
    _deletedByUser = _is.createRelationTable(
      relationFieldName: 'deletedByUser',
      field: CampusIssue.t.deletedBy,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _deletedByUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    title,
    description,
    category,
    location,
    status,
    createdAt,
    studentId,
    assignedAdminId,
    resolutionRemarks,
    updatedAt,
    resolvedAt,
    deletedAt,
    deletedBy,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'student') {
      return student;
    }
    if (relationField == 'assignedAdmin') {
      return assignedAdmin;
    }
    if (relationField == 'deletedByUser') {
      return deletedByUser;
    }
    return null;
  }
}

class CampusIssueInclude extends _is.IncludeObject {
  CampusIssueInclude._({
    _iacs.AuthUserInclude? student,
    _iacs.AuthUserInclude? assignedAdmin,
    _iacs.AuthUserInclude? deletedByUser,
  }) {
    _student = student;
    _assignedAdmin = assignedAdmin;
    _deletedByUser = deletedByUser;
  }

  _iacs.AuthUserInclude? _student;

  _iacs.AuthUserInclude? _assignedAdmin;

  _iacs.AuthUserInclude? _deletedByUser;

  @override
  Map<String, _is.Include?> get includes => {
    'student': _student,
    'assignedAdmin': _assignedAdmin,
    'deletedByUser': _deletedByUser,
  };

  @override
  _is.Table<int?> get table => CampusIssue.t;
}

class CampusIssueIncludeList extends _is.IncludeList {
  CampusIssueIncludeList._({
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CampusIssue.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CampusIssue.t;
}

class CampusIssueRepository {
  const CampusIssueRepository._();

  final attachRow = const CampusIssueAttachRowRepository._();

  final detachRow = const CampusIssueDetachRowRepository._();

  /// Returns a list of [CampusIssue]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<CampusIssue>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    _is.Transaction? transaction,
    CampusIssueInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CampusIssue>(
      where: where?.call(CampusIssue.t),
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CampusIssue]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `CampusIssue.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<CampusIssue>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    CampusIssueInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CampusIssue>(
      where: where?.call(CampusIssue.t),
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CampusIssue] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<CampusIssue?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    int? offset,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    _is.Transaction? transaction,
    CampusIssueInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CampusIssue>(
      where: where?.call(CampusIssue.t),
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CampusIssue] by its [id] or null if no such row exists.
  Future<CampusIssue?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    CampusIssueInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CampusIssue>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CampusIssue]s in the list and returns the inserted rows.
  ///
  /// The returned [CampusIssue]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> insert(
    _is.DatabaseSession session,
    List<CampusIssue> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CampusIssue>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CampusIssue] and returns the inserted row.
  ///
  /// The returned [CampusIssue] will have its `id` field set.
  Future<CampusIssue> insertRow(
    _is.DatabaseSession session,
    CampusIssue row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CampusIssue>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CampusIssue]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [CampusIssue]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> upsert(
    _is.DatabaseSession session,
    List<CampusIssue> rows, {
    required _is.ColumnSelections<CampusIssueTable> conflictColumns,
    _is.ColumnSelections<CampusIssueTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusIssueTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CampusIssue>(
      rows,
      conflictColumns: conflictColumns(CampusIssue.t),
      updateColumns: updateColumns?.call(CampusIssue.t),
      updateWhere: updateWhere?.call(CampusIssue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CampusIssue] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [CampusIssue] will have its `id` field set.
  Future<CampusIssue?> upsertRow(
    _is.DatabaseSession session,
    CampusIssue row, {
    required _is.ColumnSelections<CampusIssueTable> conflictColumns,
    _is.ColumnSelections<CampusIssueTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusIssueTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CampusIssue>(
      row,
      conflictColumns: conflictColumns(CampusIssue.t),
      updateColumns: updateColumns?.call(CampusIssue.t),
      updateWhere: updateWhere?.call(CampusIssue.t),
      transaction: transaction,
    );
  }

  /// Updates all [CampusIssue]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> update(
    _is.DatabaseSession session,
    List<CampusIssue> rows, {
    _is.ColumnSelections<CampusIssueTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CampusIssue>(
      rows,
      columns: columns?.call(CampusIssue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CampusIssue]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CampusIssue> updateRow(
    _is.DatabaseSession session,
    CampusIssue row, {
    _is.ColumnSelections<CampusIssueTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CampusIssue>(
      row,
      columns: columns?.call(CampusIssue.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CampusIssue] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CampusIssue?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CampusIssueUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CampusIssue>(
      id,
      columnValues: columnValues(CampusIssue.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CampusIssue]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CampusIssueUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CampusIssueTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CampusIssue>(
      columnValues: columnValues(CampusIssue.t.updateTable),
      where: where(CampusIssue.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CampusIssue]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> delete(
    _is.DatabaseSession session,
    List<CampusIssue> rows, {
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CampusIssue>(
      rows,
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CampusIssue].
  Future<CampusIssue> deleteRow(
    _is.DatabaseSession session,
    CampusIssue row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CampusIssue>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusIssue>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusIssueTable> where,
    _is.OrderByBuilder<CampusIssueTable>? orderBy,
    _is.OrderByListBuilder<CampusIssueTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CampusIssue>(
      where: where(CampusIssue.t),
      orderBy: orderBy?.call(CampusIssue.t),
      orderByList: orderByList?.call(CampusIssue.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusIssueTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CampusIssue>(
      where: where?.call(CampusIssue.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CampusIssue] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusIssueTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CampusIssue>(
      where: where(CampusIssue.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CampusIssueAttachRowRepository {
  const CampusIssueAttachRowRepository._();

  /// Creates a relation between the given [CampusIssue] and [AuthUser]
  /// by setting the [CampusIssue]'s foreign key `studentId` to refer to the [AuthUser].
  Future<void> student(
    _is.DatabaseSession session,
    CampusIssue campusIssue,
    _iacs.AuthUser student, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }
    if (student.id == null) {
      throw ArgumentError.notNull('student.id');
    }

    var $campusIssue = campusIssue.copyWith(studentId: student.id);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.studentId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [CampusIssue] and [AuthUser]
  /// by setting the [CampusIssue]'s foreign key `assignedAdminId` to refer to the [AuthUser].
  Future<void> assignedAdmin(
    _is.DatabaseSession session,
    CampusIssue campusIssue,
    _iacs.AuthUser assignedAdmin, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }
    if (assignedAdmin.id == null) {
      throw ArgumentError.notNull('assignedAdmin.id');
    }

    var $campusIssue = campusIssue.copyWith(assignedAdminId: assignedAdmin.id);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.assignedAdminId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [CampusIssue] and [AuthUser]
  /// by setting the [CampusIssue]'s foreign key `deletedBy` to refer to the [AuthUser].
  Future<void> deletedByUser(
    _is.DatabaseSession session,
    CampusIssue campusIssue,
    _iacs.AuthUser deletedByUser, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }
    if (deletedByUser.id == null) {
      throw ArgumentError.notNull('deletedByUser.id');
    }

    var $campusIssue = campusIssue.copyWith(deletedBy: deletedByUser.id);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.deletedBy],
      transaction: transaction,
    );
  }
}

class CampusIssueDetachRowRepository {
  const CampusIssueDetachRowRepository._();

  /// Detaches the relation between this [CampusIssue] and the [AuthUser] set in `student`
  /// by setting the [CampusIssue]'s foreign key `studentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> student(
    _is.DatabaseSession session,
    CampusIssue campusIssue, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }

    var $campusIssue = campusIssue.copyWith(studentId: null);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.studentId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [CampusIssue] and the [AuthUser] set in `assignedAdmin`
  /// by setting the [CampusIssue]'s foreign key `assignedAdminId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> assignedAdmin(
    _is.DatabaseSession session,
    CampusIssue campusIssue, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }

    var $campusIssue = campusIssue.copyWith(assignedAdminId: null);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.assignedAdminId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [CampusIssue] and the [AuthUser] set in `deletedByUser`
  /// by setting the [CampusIssue]'s foreign key `deletedBy` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> deletedByUser(
    _is.DatabaseSession session,
    CampusIssue campusIssue, {
    _is.Transaction? transaction,
  }) async {
    if (campusIssue.id == null) {
      throw ArgumentError.notNull('campusIssue.id');
    }

    var $campusIssue = campusIssue.copyWith(deletedBy: null);
    await session.db.updateRow<CampusIssue>(
      $campusIssue,
      columns: [CampusIssue.t.deletedBy],
      transaction: transaction,
    );
  }
}
