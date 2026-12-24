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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class ComplaintStatusHistory
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
    _is.UuidValue? updatedBy,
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
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['updatedBy']),
      updatedByName: jsonSerialization['updatedByName'] as String?,
      remarks: jsonSerialization['remarks'] as String?,
      changedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['changedAt'],
      ),
    );
  }

  static final t = ComplaintStatusHistoryTable();

  static const db = ComplaintStatusHistoryRepository._();

  @override
  int? id;

  int issueId;

  String? previousStatus;

  String newStatus;

  _is.UuidValue? updatedBy;

  String? updatedByName;

  String? remarks;

  DateTime changedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ComplaintStatusHistory]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ComplaintStatusHistory copyWith({
    int? id,
    int? issueId,
    String? previousStatus,
    String? newStatus,
    _is.UuidValue? updatedBy = const _is.$UndefinedUuidValue(),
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

  static ComplaintStatusHistoryInclude include() {
    return ComplaintStatusHistoryInclude._();
  }

  static ComplaintStatusHistoryIncludeList includeList({
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    ComplaintStatusHistoryInclude? include,
  }) {
    return ComplaintStatusHistoryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ComplaintStatusHistoryImpl extends ComplaintStatusHistory {
  _ComplaintStatusHistoryImpl({
    int? id,
    required int issueId,
    String? previousStatus,
    required String newStatus,
    _is.UuidValue? updatedBy,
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
  @_is.useResult
  @override
  ComplaintStatusHistory copyWith({
    Object? id = _Undefined,
    int? issueId,
    Object? previousStatus = _Undefined,
    String? newStatus,
    _is.UuidValue? updatedBy = const _is.$UndefinedUuidValue(),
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
      updatedBy: updatedBy is _is.UndefinedSentinel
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

class ComplaintStatusHistoryUpdateTable
    extends _is.UpdateTable<ComplaintStatusHistoryTable> {
  ComplaintStatusHistoryUpdateTable(super.table);

  _is.ColumnValue<int, int> issueId(int value) => _is.ColumnValue(
    table.issueId,
    value,
  );

  _is.ColumnValue<String, String> previousStatus(String? value) =>
      _is.ColumnValue(
        table.previousStatus,
        value,
      );

  _is.ColumnValue<String, String> newStatus(String value) => _is.ColumnValue(
    table.newStatus,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> updatedBy(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.updatedBy,
    value,
  );

  _is.ColumnValue<String, String> updatedByName(String? value) =>
      _is.ColumnValue(
        table.updatedByName,
        value,
      );

  _is.ColumnValue<String, String> remarks(String? value) => _is.ColumnValue(
    table.remarks,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> changedAt(DateTime value) =>
      _is.ColumnValue(
        table.changedAt,
        value,
      );
}

class ComplaintStatusHistoryTable extends _is.Table<int?> {
  ComplaintStatusHistoryTable({super.tableRelation})
    : super(tableName: 'complaint_status_history') {
    updateTable = ComplaintStatusHistoryUpdateTable(this);
    issueId = _is.ColumnInt(
      'issueId',
      this,
    );
    previousStatus = _is.ColumnString(
      'previousStatus',
      this,
    );
    newStatus = _is.ColumnString(
      'newStatus',
      this,
    );
    updatedBy = _is.ColumnUuid(
      'updatedBy',
      this,
    );
    updatedByName = _is.ColumnString(
      'updatedByName',
      this,
    );
    remarks = _is.ColumnString(
      'remarks',
      this,
    );
    changedAt = _is.ColumnDateTime(
      'changedAt',
      this,
    );
  }

  late final ComplaintStatusHistoryUpdateTable updateTable;

  late final _is.ColumnInt issueId;

  late final _is.ColumnString previousStatus;

  late final _is.ColumnString newStatus;

  late final _is.ColumnUuid updatedBy;

  late final _is.ColumnString updatedByName;

  late final _is.ColumnString remarks;

  late final _is.ColumnDateTime changedAt;

  @override
  List<_is.Column> get columns => [
    id,
    issueId,
    previousStatus,
    newStatus,
    updatedBy,
    updatedByName,
    remarks,
    changedAt,
  ];
}

class ComplaintStatusHistoryInclude extends _is.IncludeObject {
  ComplaintStatusHistoryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ComplaintStatusHistory.t;
}

class ComplaintStatusHistoryIncludeList extends _is.IncludeList {
  ComplaintStatusHistoryIncludeList._({
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ComplaintStatusHistory.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ComplaintStatusHistory.t;
}

class ComplaintStatusHistoryRepository {
  const ComplaintStatusHistoryRepository._();

  /// Returns a list of [ComplaintStatusHistory]s matching the given query parameters.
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
  Future<List<ComplaintStatusHistory>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ComplaintStatusHistory>(
      where: where?.call(ComplaintStatusHistory.t),
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ComplaintStatusHistory]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ComplaintStatusHistory.t`.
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
  _ida.Stream<List<ComplaintStatusHistory>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ComplaintStatusHistory>(
      where: where?.call(ComplaintStatusHistory.t),
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ComplaintStatusHistory] matching the given query parameters.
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
  Future<ComplaintStatusHistory?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    int? offset,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ComplaintStatusHistory>(
      where: where?.call(ComplaintStatusHistory.t),
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ComplaintStatusHistory] by its [id] or null if no such row exists.
  Future<ComplaintStatusHistory?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ComplaintStatusHistory>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ComplaintStatusHistory]s in the list and returns the inserted rows.
  ///
  /// The returned [ComplaintStatusHistory]s will have their `id` fields set.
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
  Future<List<ComplaintStatusHistory>> insert(
    _is.DatabaseSession session,
    List<ComplaintStatusHistory> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ComplaintStatusHistory>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ComplaintStatusHistory] and returns the inserted row.
  ///
  /// The returned [ComplaintStatusHistory] will have its `id` field set.
  Future<ComplaintStatusHistory> insertRow(
    _is.DatabaseSession session,
    ComplaintStatusHistory row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ComplaintStatusHistory>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ComplaintStatusHistory]s in the list and returns the resulting rows.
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
  /// The returned [ComplaintStatusHistory]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ComplaintStatusHistory>> upsert(
    _is.DatabaseSession session,
    List<ComplaintStatusHistory> rows, {
    required _is.ColumnSelections<ComplaintStatusHistoryTable> conflictColumns,
    _is.ColumnSelections<ComplaintStatusHistoryTable>? updateColumns,
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ComplaintStatusHistory>(
      rows,
      conflictColumns: conflictColumns(ComplaintStatusHistory.t),
      updateColumns: updateColumns?.call(ComplaintStatusHistory.t),
      updateWhere: updateWhere?.call(ComplaintStatusHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ComplaintStatusHistory] and returns the resulting row.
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
  /// The returned [ComplaintStatusHistory] will have its `id` field set.
  Future<ComplaintStatusHistory?> upsertRow(
    _is.DatabaseSession session,
    ComplaintStatusHistory row, {
    required _is.ColumnSelections<ComplaintStatusHistoryTable> conflictColumns,
    _is.ColumnSelections<ComplaintStatusHistoryTable>? updateColumns,
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ComplaintStatusHistory>(
      row,
      conflictColumns: conflictColumns(ComplaintStatusHistory.t),
      updateColumns: updateColumns?.call(ComplaintStatusHistory.t),
      updateWhere: updateWhere?.call(ComplaintStatusHistory.t),
      transaction: transaction,
    );
  }

  /// Updates all [ComplaintStatusHistory]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ComplaintStatusHistory>> update(
    _is.DatabaseSession session,
    List<ComplaintStatusHistory> rows, {
    _is.ColumnSelections<ComplaintStatusHistoryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ComplaintStatusHistory>(
      rows,
      columns: columns?.call(ComplaintStatusHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ComplaintStatusHistory]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ComplaintStatusHistory> updateRow(
    _is.DatabaseSession session,
    ComplaintStatusHistory row, {
    _is.ColumnSelections<ComplaintStatusHistoryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ComplaintStatusHistory>(
      row,
      columns: columns?.call(ComplaintStatusHistory.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ComplaintStatusHistory] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ComplaintStatusHistory?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ComplaintStatusHistoryUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ComplaintStatusHistory>(
      id,
      columnValues: columnValues(ComplaintStatusHistory.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ComplaintStatusHistory]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ComplaintStatusHistory>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ComplaintStatusHistoryUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ComplaintStatusHistoryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ComplaintStatusHistory>(
      columnValues: columnValues(ComplaintStatusHistory.t.updateTable),
      where: where(ComplaintStatusHistory.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ComplaintStatusHistory]s in the list and returns the deleted rows.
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
  Future<List<ComplaintStatusHistory>> delete(
    _is.DatabaseSession session,
    List<ComplaintStatusHistory> rows, {
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ComplaintStatusHistory>(
      rows,
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ComplaintStatusHistory].
  Future<ComplaintStatusHistory> deleteRow(
    _is.DatabaseSession session,
    ComplaintStatusHistory row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ComplaintStatusHistory>(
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
  Future<List<ComplaintStatusHistory>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ComplaintStatusHistoryTable> where,
    _is.OrderByBuilder<ComplaintStatusHistoryTable>? orderBy,
    _is.OrderByListBuilder<ComplaintStatusHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ComplaintStatusHistory>(
      where: where(ComplaintStatusHistory.t),
      orderBy: orderBy?.call(ComplaintStatusHistory.t),
      orderByList: orderByList?.call(ComplaintStatusHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ComplaintStatusHistoryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ComplaintStatusHistory>(
      where: where?.call(ComplaintStatusHistory.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ComplaintStatusHistory] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ComplaintStatusHistoryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ComplaintStatusHistory>(
      where: where(ComplaintStatusHistory.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
