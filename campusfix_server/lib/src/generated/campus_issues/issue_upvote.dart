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
import '../campus_issues/campus_issue.dart' as _iyu5dlgq;

abstract class IssueUpvote
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  IssueUpvote._({
    this.id,
    required this.issueId,
    this.issue,
    required this.userId,
    this.user,
    required this.createdAt,
  });

  factory IssueUpvote({
    int? id,
    required int issueId,
    _iyu5dlgq.CampusIssue? issue,
    required _is.UuidValue userId,
    _iacs.AuthUser? user,
    required DateTime createdAt,
  }) = _IssueUpvoteImpl;

  factory IssueUpvote.fromJson(Map<String, dynamic> jsonSerialization) {
    return IssueUpvote(
      id: jsonSerialization['id'] as int?,
      issueId: jsonSerialization['issueId'] as int,
      issue: jsonSerialization['issue'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
              jsonSerialization['issue'],
            ),
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['user'],
            ),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = IssueUpvoteTable();

  static const db = IssueUpvoteRepository._();

  @override
  int? id;

  int issueId;

  _iyu5dlgq.CampusIssue? issue;

  _is.UuidValue userId;

  _iacs.AuthUser? user;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [IssueUpvote]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  IssueUpvote copyWith({
    int? id,
    int? issueId,
    _iyu5dlgq.CampusIssue? issue = const _UndefinedIssueUpvote$issue(),
    _is.UuidValue? userId,
    _iacs.AuthUser? user = const _UndefinedIssueUpvote$user(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IssueUpvote',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (issue != null) 'issue': issue?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IssueUpvote',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (issue != null) 'issue': issue?.toJsonForProtocol(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static IssueUpvoteInclude include({
    _iyu5dlgq.CampusIssueInclude? issue,
    _iacs.AuthUserInclude? user,
  }) {
    return IssueUpvoteInclude._(
      issue: issue,
      user: user,
    );
  }

  static IssueUpvoteIncludeList includeList({
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    IssueUpvoteInclude? include,
  }) {
    return IssueUpvoteIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedIssueUpvote$issue extends _is.UndefinedSentinel
    implements _iyu5dlgq.CampusIssue {
  const _UndefinedIssueUpvote$issue();
}

class _UndefinedIssueUpvote$user extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedIssueUpvote$user();
}

class _IssueUpvoteImpl extends IssueUpvote {
  _IssueUpvoteImpl({
    int? id,
    required int issueId,
    _iyu5dlgq.CampusIssue? issue,
    required _is.UuidValue userId,
    _iacs.AuthUser? user,
    required DateTime createdAt,
  }) : super._(
         id: id,
         issueId: issueId,
         issue: issue,
         userId: userId,
         user: user,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IssueUpvote]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  IssueUpvote copyWith({
    Object? id = _Undefined,
    int? issueId,
    _iyu5dlgq.CampusIssue? issue = const _UndefinedIssueUpvote$issue(),
    _is.UuidValue? userId,
    _iacs.AuthUser? user = const _UndefinedIssueUpvote$user(),
    DateTime? createdAt,
  }) {
    return IssueUpvote(
      id: id is int? ? id : this.id,
      issueId: issueId ?? this.issueId,
      issue: issue is _is.UndefinedSentinel ? this.issue?.copyWith() : issue,
      userId: userId ?? this.userId,
      user: user is _is.UndefinedSentinel ? this.user?.copyWith() : user,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class IssueUpvoteUpdateTable extends _is.UpdateTable<IssueUpvoteTable> {
  IssueUpvoteUpdateTable(super.table);

  _is.ColumnValue<int, int> issueId(int value) => _is.ColumnValue(
    table.issueId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class IssueUpvoteTable extends _is.Table<int?> {
  IssueUpvoteTable({super.tableRelation}) : super(tableName: 'issue_upvote') {
    updateTable = IssueUpvoteUpdateTable(this);
    issueId = _is.ColumnInt(
      'issueId',
      this,
    );
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final IssueUpvoteUpdateTable updateTable;

  late final _is.ColumnInt issueId;

  _iyu5dlgq.CampusIssueTable? _issue;

  late final _is.ColumnUuid userId;

  _iacs.AuthUserTable? _user;

  late final _is.ColumnDateTime createdAt;

  _iyu5dlgq.CampusIssueTable get issue {
    if (_issue != null) return _issue!;
    _issue = _is.createRelationTable(
      relationFieldName: 'issue',
      field: IssueUpvote.t.issueId,
      foreignField: _iyu5dlgq.CampusIssue.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iyu5dlgq.CampusIssueTable(tableRelation: foreignTableRelation),
    );
    return _issue!;
  }

  _iacs.AuthUserTable get user {
    if (_user != null) return _user!;
    _user = _is.createRelationTable(
      relationFieldName: 'user',
      field: IssueUpvote.t.userId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _user!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    issueId,
    userId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'issue') {
      return issue;
    }
    if (relationField == 'user') {
      return user;
    }
    return null;
  }
}

class IssueUpvoteInclude extends _is.IncludeObject {
  IssueUpvoteInclude._({
    _iyu5dlgq.CampusIssueInclude? issue,
    _iacs.AuthUserInclude? user,
  }) {
    _issue = issue;
    _user = user;
  }

  _iyu5dlgq.CampusIssueInclude? _issue;

  _iacs.AuthUserInclude? _user;

  @override
  Map<String, _is.Include?> get includes => {
    'issue': _issue,
    'user': _user,
  };

  @override
  _is.Table<int?> get table => IssueUpvote.t;
}

class IssueUpvoteIncludeList extends _is.IncludeList {
  IssueUpvoteIncludeList._({
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(IssueUpvote.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => IssueUpvote.t;
}

class IssueUpvoteRepository {
  const IssueUpvoteRepository._();

  final attachRow = const IssueUpvoteAttachRowRepository._();

  /// Returns a list of [IssueUpvote]s matching the given query parameters.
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
  Future<List<IssueUpvote>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    _is.Transaction? transaction,
    IssueUpvoteInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<IssueUpvote>(
      where: where?.call(IssueUpvote.t),
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [IssueUpvote]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `IssueUpvote.t`.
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
  _ida.Stream<List<IssueUpvote>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    IssueUpvoteInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<IssueUpvote>(
      where: where?.call(IssueUpvote.t),
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [IssueUpvote] matching the given query parameters.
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
  Future<IssueUpvote?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    int? offset,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    _is.Transaction? transaction,
    IssueUpvoteInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<IssueUpvote>(
      where: where?.call(IssueUpvote.t),
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [IssueUpvote] by its [id] or null if no such row exists.
  Future<IssueUpvote?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    IssueUpvoteInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<IssueUpvote>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [IssueUpvote]s in the list and returns the inserted rows.
  ///
  /// The returned [IssueUpvote]s will have their `id` fields set.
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
  Future<List<IssueUpvote>> insert(
    _is.DatabaseSession session,
    List<IssueUpvote> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<IssueUpvote>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [IssueUpvote] and returns the inserted row.
  ///
  /// The returned [IssueUpvote] will have its `id` field set.
  Future<IssueUpvote> insertRow(
    _is.DatabaseSession session,
    IssueUpvote row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<IssueUpvote>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [IssueUpvote]s in the list and returns the resulting rows.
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
  /// The returned [IssueUpvote]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueUpvote>> upsert(
    _is.DatabaseSession session,
    List<IssueUpvote> rows, {
    required _is.ColumnSelections<IssueUpvoteTable> conflictColumns,
    _is.ColumnSelections<IssueUpvoteTable>? updateColumns,
    _is.WhereExpressionBuilder<IssueUpvoteTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<IssueUpvote>(
      rows,
      conflictColumns: conflictColumns(IssueUpvote.t),
      updateColumns: updateColumns?.call(IssueUpvote.t),
      updateWhere: updateWhere?.call(IssueUpvote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [IssueUpvote] and returns the resulting row.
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
  /// The returned [IssueUpvote] will have its `id` field set.
  Future<IssueUpvote?> upsertRow(
    _is.DatabaseSession session,
    IssueUpvote row, {
    required _is.ColumnSelections<IssueUpvoteTable> conflictColumns,
    _is.ColumnSelections<IssueUpvoteTable>? updateColumns,
    _is.WhereExpressionBuilder<IssueUpvoteTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<IssueUpvote>(
      row,
      conflictColumns: conflictColumns(IssueUpvote.t),
      updateColumns: updateColumns?.call(IssueUpvote.t),
      updateWhere: updateWhere?.call(IssueUpvote.t),
      transaction: transaction,
    );
  }

  /// Updates all [IssueUpvote]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueUpvote>> update(
    _is.DatabaseSession session,
    List<IssueUpvote> rows, {
    _is.ColumnSelections<IssueUpvoteTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<IssueUpvote>(
      rows,
      columns: columns?.call(IssueUpvote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [IssueUpvote]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<IssueUpvote> updateRow(
    _is.DatabaseSession session,
    IssueUpvote row, {
    _is.ColumnSelections<IssueUpvoteTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<IssueUpvote>(
      row,
      columns: columns?.call(IssueUpvote.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IssueUpvote] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<IssueUpvote?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<IssueUpvoteUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<IssueUpvote>(
      id,
      columnValues: columnValues(IssueUpvote.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [IssueUpvote]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueUpvote>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<IssueUpvoteUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<IssueUpvoteTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<IssueUpvote>(
      columnValues: columnValues(IssueUpvote.t.updateTable),
      where: where(IssueUpvote.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [IssueUpvote]s in the list and returns the deleted rows.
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
  Future<List<IssueUpvote>> delete(
    _is.DatabaseSession session,
    List<IssueUpvote> rows, {
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<IssueUpvote>(
      rows,
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [IssueUpvote].
  Future<IssueUpvote> deleteRow(
    _is.DatabaseSession session,
    IssueUpvote row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<IssueUpvote>(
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
  Future<List<IssueUpvote>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IssueUpvoteTable> where,
    _is.OrderByBuilder<IssueUpvoteTable>? orderBy,
    _is.OrderByListBuilder<IssueUpvoteTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<IssueUpvote>(
      where: where(IssueUpvote.t),
      orderBy: orderBy?.call(IssueUpvote.t),
      orderByList: orderByList?.call(IssueUpvote.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueUpvoteTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<IssueUpvote>(
      where: where?.call(IssueUpvote.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [IssueUpvote] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IssueUpvoteTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<IssueUpvote>(
      where: where(IssueUpvote.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class IssueUpvoteAttachRowRepository {
  const IssueUpvoteAttachRowRepository._();

  /// Creates a relation between the given [IssueUpvote] and [CampusIssue]
  /// by setting the [IssueUpvote]'s foreign key `issueId` to refer to the [CampusIssue].
  Future<void> issue(
    _is.DatabaseSession session,
    IssueUpvote issueUpvote,
    _iyu5dlgq.CampusIssue issue, {
    _is.Transaction? transaction,
  }) async {
    if (issueUpvote.id == null) {
      throw ArgumentError.notNull('issueUpvote.id');
    }
    if (issue.id == null) {
      throw ArgumentError.notNull('issue.id');
    }

    var $issueUpvote = issueUpvote.copyWith(issueId: issue.id);
    await session.db.updateRow<IssueUpvote>(
      $issueUpvote,
      columns: [IssueUpvote.t.issueId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [IssueUpvote] and [AuthUser]
  /// by setting the [IssueUpvote]'s foreign key `userId` to refer to the [AuthUser].
  Future<void> user(
    _is.DatabaseSession session,
    IssueUpvote issueUpvote,
    _iacs.AuthUser user, {
    _is.Transaction? transaction,
  }) async {
    if (issueUpvote.id == null) {
      throw ArgumentError.notNull('issueUpvote.id');
    }
    if (user.id == null) {
      throw ArgumentError.notNull('user.id');
    }

    var $issueUpvote = issueUpvote.copyWith(userId: user.id);
    await session.db.updateRow<IssueUpvote>(
      $issueUpvote,
      columns: [IssueUpvote.t.userId],
      transaction: transaction,
    );
  }
}
