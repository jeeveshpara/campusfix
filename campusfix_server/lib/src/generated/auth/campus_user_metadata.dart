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
import 'package:campusfix_server/src/generated/protocol.dart' as _ihd7ouaa;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import '../campus_issues/campus_department.dart' as _if1e39dt;

abstract class CampusUserMetadata
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CampusUserMetadata._({
    this.id,
    required this.authUserId,
    this.authUser,
    this.departmentId,
    this.department,
    required this.updatedAt,
  });

  factory CampusUserMetadata({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime updatedAt,
  }) = _CampusUserMetadataImpl;

  factory CampusUserMetadata.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusUserMetadata(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['authUser'],
            ),
      departmentId: jsonSerialization['departmentId'] as int?,
      department: jsonSerialization['department'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_if1e39dt.CampusDepartment>(
              jsonSerialization['department'],
            ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = CampusUserMetadataTable();

  static const db = CampusUserMetadataRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  _iacs.AuthUser? authUser;

  int? departmentId;

  _if1e39dt.CampusDepartment? department;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CampusUserMetadata]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CampusUserMetadata copyWith({
    int? id,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedCampusUserMetadata$authUser(),
    int? departmentId,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusUserMetadata$department(),
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusUserMetadata',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusUserMetadata',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      if (departmentId != null) 'departmentId': departmentId,
      if (department != null) 'department': department?.toJsonForProtocol(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static CampusUserMetadataInclude include({
    _iacs.AuthUserInclude? authUser,
    _if1e39dt.CampusDepartmentInclude? department,
  }) {
    return CampusUserMetadataInclude._(
      authUser: authUser,
      department: department,
    );
  }

  static CampusUserMetadataIncludeList includeList({
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    CampusUserMetadataInclude? include,
  }) {
    return CampusUserMetadataIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusUserMetadata$authUser extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedCampusUserMetadata$authUser();
}

class _UndefinedCampusUserMetadata$department extends _is.UndefinedSentinel
    implements _if1e39dt.CampusDepartment {
  const _UndefinedCampusUserMetadata$department();
}

class _CampusUserMetadataImpl extends CampusUserMetadata {
  _CampusUserMetadataImpl({
    int? id,
    required _is.UuidValue authUserId,
    _iacs.AuthUser? authUser,
    int? departmentId,
    _if1e39dt.CampusDepartment? department,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         departmentId: departmentId,
         department: department,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CampusUserMetadata]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CampusUserMetadata copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    _iacs.AuthUser? authUser = const _UndefinedCampusUserMetadata$authUser(),
    Object? departmentId = _Undefined,
    _if1e39dt.CampusDepartment? department =
        const _UndefinedCampusUserMetadata$department(),
    DateTime? updatedAt,
  }) {
    return CampusUserMetadata(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _is.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      departmentId: departmentId is int? ? departmentId : this.departmentId,
      department: department is _is.UndefinedSentinel
          ? this.department?.copyWith()
          : department,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CampusUserMetadataUpdateTable
    extends _is.UpdateTable<CampusUserMetadataTable> {
  CampusUserMetadataUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<int, int> departmentId(int? value) => _is.ColumnValue(
    table.departmentId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class CampusUserMetadataTable extends _is.Table<int?> {
  CampusUserMetadataTable({super.tableRelation})
    : super(tableName: 'campus_user_metadata') {
    updateTable = CampusUserMetadataUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    departmentId = _is.ColumnInt(
      'departmentId',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final CampusUserMetadataUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  _iacs.AuthUserTable? _authUser;

  late final _is.ColumnInt departmentId;

  _if1e39dt.CampusDepartmentTable? _department;

  late final _is.ColumnDateTime updatedAt;

  _iacs.AuthUserTable get authUser {
    if (_authUser != null) return _authUser!;
    _authUser = _is.createRelationTable(
      relationFieldName: 'authUser',
      field: CampusUserMetadata.t.authUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _authUser!;
  }

  _if1e39dt.CampusDepartmentTable get department {
    if (_department != null) return _department!;
    _department = _is.createRelationTable(
      relationFieldName: 'department',
      field: CampusUserMetadata.t.departmentId,
      foreignField: _if1e39dt.CampusDepartment.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _if1e39dt.CampusDepartmentTable(tableRelation: foreignTableRelation),
    );
    return _department!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    authUserId,
    departmentId,
    updatedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'authUser') {
      return authUser;
    }
    if (relationField == 'department') {
      return department;
    }
    return null;
  }
}

class CampusUserMetadataInclude extends _is.IncludeObject {
  CampusUserMetadataInclude._({
    _iacs.AuthUserInclude? authUser,
    _if1e39dt.CampusDepartmentInclude? department,
  }) {
    _authUser = authUser;
    _department = department;
  }

  _iacs.AuthUserInclude? _authUser;

  _if1e39dt.CampusDepartmentInclude? _department;

  @override
  Map<String, _is.Include?> get includes => {
    'authUser': _authUser,
    'department': _department,
  };

  @override
  _is.Table<int?> get table => CampusUserMetadata.t;
}

class CampusUserMetadataIncludeList extends _is.IncludeList {
  CampusUserMetadataIncludeList._({
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CampusUserMetadata.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CampusUserMetadata.t;
}

class CampusUserMetadataRepository {
  const CampusUserMetadataRepository._();

  final attachRow = const CampusUserMetadataAttachRowRepository._();

  final detachRow = const CampusUserMetadataDetachRowRepository._();

  /// Returns a list of [CampusUserMetadata]s matching the given query parameters.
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
  Future<List<CampusUserMetadata>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    _is.Transaction? transaction,
    CampusUserMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CampusUserMetadata>(
      where: where?.call(CampusUserMetadata.t),
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CampusUserMetadata]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CampusUserMetadata.t`.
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
  _ida.Stream<List<CampusUserMetadata>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    CampusUserMetadataInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CampusUserMetadata>(
      where: where?.call(CampusUserMetadata.t),
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CampusUserMetadata] matching the given query parameters.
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
  Future<CampusUserMetadata?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    int? offset,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    _is.Transaction? transaction,
    CampusUserMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CampusUserMetadata>(
      where: where?.call(CampusUserMetadata.t),
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CampusUserMetadata] by its [id] or null if no such row exists.
  Future<CampusUserMetadata?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    CampusUserMetadataInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CampusUserMetadata>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CampusUserMetadata]s in the list and returns the inserted rows.
  ///
  /// The returned [CampusUserMetadata]s will have their `id` fields set.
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
  Future<List<CampusUserMetadata>> insert(
    _is.DatabaseSession session,
    List<CampusUserMetadata> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CampusUserMetadata>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CampusUserMetadata] and returns the inserted row.
  ///
  /// The returned [CampusUserMetadata] will have its `id` field set.
  Future<CampusUserMetadata> insertRow(
    _is.DatabaseSession session,
    CampusUserMetadata row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CampusUserMetadata>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CampusUserMetadata]s in the list and returns the resulting rows.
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
  /// The returned [CampusUserMetadata]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusUserMetadata>> upsert(
    _is.DatabaseSession session,
    List<CampusUserMetadata> rows, {
    required _is.ColumnSelections<CampusUserMetadataTable> conflictColumns,
    _is.ColumnSelections<CampusUserMetadataTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CampusUserMetadata>(
      rows,
      conflictColumns: conflictColumns(CampusUserMetadata.t),
      updateColumns: updateColumns?.call(CampusUserMetadata.t),
      updateWhere: updateWhere?.call(CampusUserMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CampusUserMetadata] and returns the resulting row.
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
  /// The returned [CampusUserMetadata] will have its `id` field set.
  Future<CampusUserMetadata?> upsertRow(
    _is.DatabaseSession session,
    CampusUserMetadata row, {
    required _is.ColumnSelections<CampusUserMetadataTable> conflictColumns,
    _is.ColumnSelections<CampusUserMetadataTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CampusUserMetadata>(
      row,
      conflictColumns: conflictColumns(CampusUserMetadata.t),
      updateColumns: updateColumns?.call(CampusUserMetadata.t),
      updateWhere: updateWhere?.call(CampusUserMetadata.t),
      transaction: transaction,
    );
  }

  /// Updates all [CampusUserMetadata]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusUserMetadata>> update(
    _is.DatabaseSession session,
    List<CampusUserMetadata> rows, {
    _is.ColumnSelections<CampusUserMetadataTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CampusUserMetadata>(
      rows,
      columns: columns?.call(CampusUserMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CampusUserMetadata]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CampusUserMetadata> updateRow(
    _is.DatabaseSession session,
    CampusUserMetadata row, {
    _is.ColumnSelections<CampusUserMetadataTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CampusUserMetadata>(
      row,
      columns: columns?.call(CampusUserMetadata.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CampusUserMetadata] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CampusUserMetadata?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CampusUserMetadataUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CampusUserMetadata>(
      id,
      columnValues: columnValues(CampusUserMetadata.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CampusUserMetadata]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusUserMetadata>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CampusUserMetadataUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CampusUserMetadataTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CampusUserMetadata>(
      columnValues: columnValues(CampusUserMetadata.t.updateTable),
      where: where(CampusUserMetadata.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CampusUserMetadata]s in the list and returns the deleted rows.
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
  Future<List<CampusUserMetadata>> delete(
    _is.DatabaseSession session,
    List<CampusUserMetadata> rows, {
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CampusUserMetadata>(
      rows,
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CampusUserMetadata].
  Future<CampusUserMetadata> deleteRow(
    _is.DatabaseSession session,
    CampusUserMetadata row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CampusUserMetadata>(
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
  Future<List<CampusUserMetadata>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusUserMetadataTable> where,
    _is.OrderByBuilder<CampusUserMetadataTable>? orderBy,
    _is.OrderByListBuilder<CampusUserMetadataTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CampusUserMetadata>(
      where: where(CampusUserMetadata.t),
      orderBy: orderBy?.call(CampusUserMetadata.t),
      orderByList: orderByList?.call(CampusUserMetadata.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusUserMetadataTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CampusUserMetadata>(
      where: where?.call(CampusUserMetadata.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CampusUserMetadata] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusUserMetadataTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CampusUserMetadata>(
      where: where(CampusUserMetadata.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CampusUserMetadataAttachRowRepository {
  const CampusUserMetadataAttachRowRepository._();

  /// Creates a relation between the given [CampusUserMetadata] and [AuthUser]
  /// by setting the [CampusUserMetadata]'s foreign key `authUserId` to refer to the [AuthUser].
  Future<void> authUser(
    _is.DatabaseSession session,
    CampusUserMetadata campusUserMetadata,
    _iacs.AuthUser authUser, {
    _is.Transaction? transaction,
  }) async {
    if (campusUserMetadata.id == null) {
      throw ArgumentError.notNull('campusUserMetadata.id');
    }
    if (authUser.id == null) {
      throw ArgumentError.notNull('authUser.id');
    }

    var $campusUserMetadata = campusUserMetadata.copyWith(
      authUserId: authUser.id,
    );
    await session.db.updateRow<CampusUserMetadata>(
      $campusUserMetadata,
      columns: [CampusUserMetadata.t.authUserId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [CampusUserMetadata] and [CampusDepartment]
  /// by setting the [CampusUserMetadata]'s foreign key `departmentId` to refer to the [CampusDepartment].
  Future<void> department(
    _is.DatabaseSession session,
    CampusUserMetadata campusUserMetadata,
    _if1e39dt.CampusDepartment department, {
    _is.Transaction? transaction,
  }) async {
    if (campusUserMetadata.id == null) {
      throw ArgumentError.notNull('campusUserMetadata.id');
    }
    if (department.id == null) {
      throw ArgumentError.notNull('department.id');
    }

    var $campusUserMetadata = campusUserMetadata.copyWith(
      departmentId: department.id,
    );
    await session.db.updateRow<CampusUserMetadata>(
      $campusUserMetadata,
      columns: [CampusUserMetadata.t.departmentId],
      transaction: transaction,
    );
  }
}

class CampusUserMetadataDetachRowRepository {
  const CampusUserMetadataDetachRowRepository._();

  /// Detaches the relation between this [CampusUserMetadata] and the [CampusDepartment] set in `department`
  /// by setting the [CampusUserMetadata]'s foreign key `departmentId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> department(
    _is.DatabaseSession session,
    CampusUserMetadata campusUserMetadata, {
    _is.Transaction? transaction,
  }) async {
    if (campusUserMetadata.id == null) {
      throw ArgumentError.notNull('campusUserMetadata.id');
    }

    var $campusUserMetadata = campusUserMetadata.copyWith(departmentId: null);
    await session.db.updateRow<CampusUserMetadata>(
      $campusUserMetadata,
      columns: [CampusUserMetadata.t.departmentId],
      transaction: transaction,
    );
  }
}
