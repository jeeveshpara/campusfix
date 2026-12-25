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

abstract class UserDeviceToken
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  UserDeviceToken._({
    this.id,
    required this.authUserId,
    required this.fcmToken,
    required this.platform,
    this.deviceLabel,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDeviceToken({
    int? id,
    required _is.UuidValue authUserId,
    required String fcmToken,
    required String platform,
    String? deviceLabel,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _UserDeviceTokenImpl;

  factory UserDeviceToken.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserDeviceToken(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      fcmToken: jsonSerialization['fcmToken'] as String,
      platform: jsonSerialization['platform'] as String,
      deviceLabel: jsonSerialization['deviceLabel'] as String?,
      isActive: _is.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = UserDeviceTokenTable();

  static const db = UserDeviceTokenRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  String fcmToken;

  String platform;

  String? deviceLabel;

  bool isActive;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [UserDeviceToken]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  UserDeviceToken copyWith({
    int? id,
    _is.UuidValue? authUserId,
    String? fcmToken,
    String? platform,
    String? deviceLabel,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserDeviceToken',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'fcmToken': fcmToken,
      'platform': platform,
      if (deviceLabel != null) 'deviceLabel': deviceLabel,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserDeviceToken',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'fcmToken': fcmToken,
      'platform': platform,
      if (deviceLabel != null) 'deviceLabel': deviceLabel,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static UserDeviceTokenInclude include() {
    return UserDeviceTokenInclude._();
  }

  static UserDeviceTokenIncludeList includeList({
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    UserDeviceTokenInclude? include,
  }) {
    return UserDeviceTokenIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserDeviceTokenImpl extends UserDeviceToken {
  _UserDeviceTokenImpl({
    int? id,
    required _is.UuidValue authUserId,
    required String fcmToken,
    required String platform,
    String? deviceLabel,
    required bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         fcmToken: fcmToken,
         platform: platform,
         deviceLabel: deviceLabel,
         isActive: isActive,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [UserDeviceToken]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  UserDeviceToken copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    String? fcmToken,
    String? platform,
    Object? deviceLabel = _Undefined,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserDeviceToken(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      fcmToken: fcmToken ?? this.fcmToken,
      platform: platform ?? this.platform,
      deviceLabel: deviceLabel is String? ? deviceLabel : this.deviceLabel,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class UserDeviceTokenUpdateTable extends _is.UpdateTable<UserDeviceTokenTable> {
  UserDeviceTokenUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> fcmToken(String value) => _is.ColumnValue(
    table.fcmToken,
    value,
  );

  _is.ColumnValue<String, String> platform(String value) => _is.ColumnValue(
    table.platform,
    value,
  );

  _is.ColumnValue<String, String> deviceLabel(String? value) => _is.ColumnValue(
    table.deviceLabel,
    value,
  );

  _is.ColumnValue<bool, bool> isActive(bool value) => _is.ColumnValue(
    table.isActive,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class UserDeviceTokenTable extends _is.Table<int?> {
  UserDeviceTokenTable({super.tableRelation})
    : super(tableName: 'user_device_token') {
    updateTable = UserDeviceTokenUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    fcmToken = _is.ColumnString(
      'fcmToken',
      this,
    );
    platform = _is.ColumnString(
      'platform',
      this,
    );
    deviceLabel = _is.ColumnString(
      'deviceLabel',
      this,
    );
    isActive = _is.ColumnBool(
      'isActive',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final UserDeviceTokenUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  late final _is.ColumnString fcmToken;

  late final _is.ColumnString platform;

  late final _is.ColumnString deviceLabel;

  late final _is.ColumnBool isActive;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    authUserId,
    fcmToken,
    platform,
    deviceLabel,
    isActive,
    createdAt,
    updatedAt,
  ];
}

class UserDeviceTokenInclude extends _is.IncludeObject {
  UserDeviceTokenInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => UserDeviceToken.t;
}

class UserDeviceTokenIncludeList extends _is.IncludeList {
  UserDeviceTokenIncludeList._({
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UserDeviceToken.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => UserDeviceToken.t;
}

class UserDeviceTokenRepository {
  const UserDeviceTokenRepository._();

  /// Returns a list of [UserDeviceToken]s matching the given query parameters.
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
  Future<List<UserDeviceToken>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UserDeviceToken>(
      where: where?.call(UserDeviceToken.t),
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UserDeviceToken]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `UserDeviceToken.t`.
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
  _ida.Stream<List<UserDeviceToken>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UserDeviceToken>(
      where: where?.call(UserDeviceToken.t),
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UserDeviceToken] matching the given query parameters.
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
  Future<UserDeviceToken?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    int? offset,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UserDeviceToken>(
      where: where?.call(UserDeviceToken.t),
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UserDeviceToken] by its [id] or null if no such row exists.
  Future<UserDeviceToken?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UserDeviceToken>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UserDeviceToken]s in the list and returns the inserted rows.
  ///
  /// The returned [UserDeviceToken]s will have their `id` fields set.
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
  Future<List<UserDeviceToken>> insert(
    _is.DatabaseSession session,
    List<UserDeviceToken> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UserDeviceToken>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UserDeviceToken] and returns the inserted row.
  ///
  /// The returned [UserDeviceToken] will have its `id` field set.
  Future<UserDeviceToken> insertRow(
    _is.DatabaseSession session,
    UserDeviceToken row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<UserDeviceToken>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UserDeviceToken]s in the list and returns the resulting rows.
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
  /// The returned [UserDeviceToken]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserDeviceToken>> upsert(
    _is.DatabaseSession session,
    List<UserDeviceToken> rows, {
    required _is.ColumnSelections<UserDeviceTokenTable> conflictColumns,
    _is.ColumnSelections<UserDeviceTokenTable>? updateColumns,
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UserDeviceToken>(
      rows,
      conflictColumns: conflictColumns(UserDeviceToken.t),
      updateColumns: updateColumns?.call(UserDeviceToken.t),
      updateWhere: updateWhere?.call(UserDeviceToken.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UserDeviceToken] and returns the resulting row.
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
  /// The returned [UserDeviceToken] will have its `id` field set.
  Future<UserDeviceToken?> upsertRow(
    _is.DatabaseSession session,
    UserDeviceToken row, {
    required _is.ColumnSelections<UserDeviceTokenTable> conflictColumns,
    _is.ColumnSelections<UserDeviceTokenTable>? updateColumns,
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UserDeviceToken>(
      row,
      conflictColumns: conflictColumns(UserDeviceToken.t),
      updateColumns: updateColumns?.call(UserDeviceToken.t),
      updateWhere: updateWhere?.call(UserDeviceToken.t),
      transaction: transaction,
    );
  }

  /// Updates all [UserDeviceToken]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserDeviceToken>> update(
    _is.DatabaseSession session,
    List<UserDeviceToken> rows, {
    _is.ColumnSelections<UserDeviceTokenTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UserDeviceToken>(
      rows,
      columns: columns?.call(UserDeviceToken.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UserDeviceToken]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UserDeviceToken> updateRow(
    _is.DatabaseSession session,
    UserDeviceToken row, {
    _is.ColumnSelections<UserDeviceTokenTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<UserDeviceToken>(
      row,
      columns: columns?.call(UserDeviceToken.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UserDeviceToken] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UserDeviceToken?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<UserDeviceTokenUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<UserDeviceToken>(
      id,
      columnValues: columnValues(UserDeviceToken.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UserDeviceToken]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserDeviceToken>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UserDeviceTokenUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<UserDeviceTokenTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UserDeviceToken>(
      columnValues: columnValues(UserDeviceToken.t.updateTable),
      where: where(UserDeviceToken.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UserDeviceToken]s in the list and returns the deleted rows.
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
  Future<List<UserDeviceToken>> delete(
    _is.DatabaseSession session,
    List<UserDeviceToken> rows, {
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UserDeviceToken>(
      rows,
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UserDeviceToken].
  Future<UserDeviceToken> deleteRow(
    _is.DatabaseSession session,
    UserDeviceToken row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UserDeviceToken>(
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
  Future<List<UserDeviceToken>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserDeviceTokenTable> where,
    _is.OrderByBuilder<UserDeviceTokenTable>? orderBy,
    _is.OrderByListBuilder<UserDeviceTokenTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UserDeviceToken>(
      where: where(UserDeviceToken.t),
      orderBy: orderBy?.call(UserDeviceToken.t),
      orderByList: orderByList?.call(UserDeviceToken.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserDeviceTokenTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<UserDeviceToken>(
      where: where?.call(UserDeviceToken.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UserDeviceToken] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserDeviceTokenTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UserDeviceToken>(
      where: where(UserDeviceToken.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
