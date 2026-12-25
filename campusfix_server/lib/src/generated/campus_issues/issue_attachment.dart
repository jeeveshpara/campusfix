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

abstract class IssueAttachment
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  IssueAttachment._({
    this.id,
    required this.issueId,
    this.uploaderId,
    this.uploader,
    this.uploaderName,
    required this.kind,
    required this.storageId,
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
  });

  factory IssueAttachment({
    int? id,
    required int issueId,
    _is.UuidValue? uploaderId,
    _iacs.AuthUser? uploader,
    String? uploaderName,
    required String kind,
    required String storageId,
    required String storagePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required DateTime createdAt,
  }) = _IssueAttachmentImpl;

  factory IssueAttachment.fromJson(Map<String, dynamic> jsonSerialization) {
    return IssueAttachment(
      id: jsonSerialization['id'] as int?,
      issueId: jsonSerialization['issueId'] as int,
      uploaderId: jsonSerialization['uploaderId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['uploaderId'],
            ),
      uploader: jsonSerialization['uploader'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['uploader'],
            ),
      uploaderName: jsonSerialization['uploaderName'] as String?,
      kind: jsonSerialization['kind'] as String,
      storageId: jsonSerialization['storageId'] as String,
      storagePath: jsonSerialization['storagePath'] as String,
      fileName: jsonSerialization['fileName'] as String,
      mimeType: jsonSerialization['mimeType'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = IssueAttachmentTable();

  static const db = IssueAttachmentRepository._();

  @override
  int? id;

  int issueId;

  _is.UuidValue? uploaderId;

  _iacs.AuthUser? uploader;

  String? uploaderName;

  String kind;

  String storageId;

  String storagePath;

  String fileName;

  String mimeType;

  int sizeBytes;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [IssueAttachment]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  IssueAttachment copyWith({
    int? id,
    int? issueId,
    _is.UuidValue? uploaderId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? uploader = const _UndefinedIssueAttachment$uploader(),
    String? uploaderName,
    String? kind,
    String? storageId,
    String? storagePath,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IssueAttachment',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (uploaderId != null) 'uploaderId': uploaderId?.toJson(),
      if (uploader != null) 'uploader': uploader?.toJson(),
      if (uploaderName != null) 'uploaderName': uploaderName,
      'kind': kind,
      'storageId': storageId,
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IssueAttachment',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (uploaderId != null) 'uploaderId': uploaderId?.toJson(),
      if (uploader != null) 'uploader': uploader?.toJson(),
      if (uploaderName != null) 'uploaderName': uploaderName,
      'kind': kind,
      'storageId': storageId,
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  static IssueAttachmentInclude include({_iacs.AuthUserInclude? uploader}) {
    return IssueAttachmentInclude._(uploader: uploader);
  }

  static IssueAttachmentIncludeList includeList({
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    IssueAttachmentInclude? include,
  }) {
    return IssueAttachmentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedIssueAttachment$uploader extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedIssueAttachment$uploader();
}

class _IssueAttachmentImpl extends IssueAttachment {
  _IssueAttachmentImpl({
    int? id,
    required int issueId,
    _is.UuidValue? uploaderId,
    _iacs.AuthUser? uploader,
    String? uploaderName,
    required String kind,
    required String storageId,
    required String storagePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required DateTime createdAt,
  }) : super._(
         id: id,
         issueId: issueId,
         uploaderId: uploaderId,
         uploader: uploader,
         uploaderName: uploaderName,
         kind: kind,
         storageId: storageId,
         storagePath: storagePath,
         fileName: fileName,
         mimeType: mimeType,
         sizeBytes: sizeBytes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IssueAttachment]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  IssueAttachment copyWith({
    Object? id = _Undefined,
    int? issueId,
    _is.UuidValue? uploaderId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? uploader = const _UndefinedIssueAttachment$uploader(),
    Object? uploaderName = _Undefined,
    String? kind,
    String? storageId,
    String? storagePath,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    DateTime? createdAt,
  }) {
    return IssueAttachment(
      id: id is int? ? id : this.id,
      issueId: issueId ?? this.issueId,
      uploaderId: uploaderId is _is.UndefinedSentinel
          ? this.uploaderId
          : uploaderId,
      uploader: uploader is _is.UndefinedSentinel
          ? this.uploader?.copyWith()
          : uploader,
      uploaderName: uploaderName is String? ? uploaderName : this.uploaderName,
      kind: kind ?? this.kind,
      storageId: storageId ?? this.storageId,
      storagePath: storagePath ?? this.storagePath,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class IssueAttachmentUpdateTable extends _is.UpdateTable<IssueAttachmentTable> {
  IssueAttachmentUpdateTable(super.table);

  _is.ColumnValue<int, int> issueId(int value) => _is.ColumnValue(
    table.issueId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> uploaderId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.uploaderId,
    value,
  );

  _is.ColumnValue<String, String> uploaderName(String? value) =>
      _is.ColumnValue(
        table.uploaderName,
        value,
      );

  _is.ColumnValue<String, String> kind(String value) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<String, String> storageId(String value) => _is.ColumnValue(
    table.storageId,
    value,
  );

  _is.ColumnValue<String, String> storagePath(String value) => _is.ColumnValue(
    table.storagePath,
    value,
  );

  _is.ColumnValue<String, String> fileName(String value) => _is.ColumnValue(
    table.fileName,
    value,
  );

  _is.ColumnValue<String, String> mimeType(String value) => _is.ColumnValue(
    table.mimeType,
    value,
  );

  _is.ColumnValue<int, int> sizeBytes(int value) => _is.ColumnValue(
    table.sizeBytes,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class IssueAttachmentTable extends _is.Table<int?> {
  IssueAttachmentTable({super.tableRelation})
    : super(tableName: 'issue_attachment') {
    updateTable = IssueAttachmentUpdateTable(this);
    issueId = _is.ColumnInt(
      'issueId',
      this,
    );
    uploaderId = _is.ColumnUuid(
      'uploaderId',
      this,
    );
    uploaderName = _is.ColumnString(
      'uploaderName',
      this,
    );
    kind = _is.ColumnString(
      'kind',
      this,
    );
    storageId = _is.ColumnString(
      'storageId',
      this,
    );
    storagePath = _is.ColumnString(
      'storagePath',
      this,
    );
    fileName = _is.ColumnString(
      'fileName',
      this,
    );
    mimeType = _is.ColumnString(
      'mimeType',
      this,
    );
    sizeBytes = _is.ColumnInt(
      'sizeBytes',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final IssueAttachmentUpdateTable updateTable;

  late final _is.ColumnInt issueId;

  late final _is.ColumnUuid uploaderId;

  _iacs.AuthUserTable? _uploader;

  late final _is.ColumnString uploaderName;

  late final _is.ColumnString kind;

  late final _is.ColumnString storageId;

  late final _is.ColumnString storagePath;

  late final _is.ColumnString fileName;

  late final _is.ColumnString mimeType;

  late final _is.ColumnInt sizeBytes;

  late final _is.ColumnDateTime createdAt;

  _iacs.AuthUserTable get uploader {
    if (_uploader != null) return _uploader!;
    _uploader = _is.createRelationTable(
      relationFieldName: 'uploader',
      field: IssueAttachment.t.uploaderId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _uploader!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    issueId,
    uploaderId,
    uploaderName,
    kind,
    storageId,
    storagePath,
    fileName,
    mimeType,
    sizeBytes,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'uploader') {
      return uploader;
    }
    return null;
  }
}

class IssueAttachmentInclude extends _is.IncludeObject {
  IssueAttachmentInclude._({_iacs.AuthUserInclude? uploader}) {
    _uploader = uploader;
  }

  _iacs.AuthUserInclude? _uploader;

  @override
  Map<String, _is.Include?> get includes => {'uploader': _uploader};

  @override
  _is.Table<int?> get table => IssueAttachment.t;
}

class IssueAttachmentIncludeList extends _is.IncludeList {
  IssueAttachmentIncludeList._({
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(IssueAttachment.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => IssueAttachment.t;
}

class IssueAttachmentRepository {
  const IssueAttachmentRepository._();

  final attachRow = const IssueAttachmentAttachRowRepository._();

  final detachRow = const IssueAttachmentDetachRowRepository._();

  /// Returns a list of [IssueAttachment]s matching the given query parameters.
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
  Future<List<IssueAttachment>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    _is.Transaction? transaction,
    IssueAttachmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<IssueAttachment>(
      where: where?.call(IssueAttachment.t),
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [IssueAttachment]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `IssueAttachment.t`.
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
  _ida.Stream<List<IssueAttachment>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    IssueAttachmentInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<IssueAttachment>(
      where: where?.call(IssueAttachment.t),
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [IssueAttachment] matching the given query parameters.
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
  Future<IssueAttachment?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    int? offset,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    _is.Transaction? transaction,
    IssueAttachmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<IssueAttachment>(
      where: where?.call(IssueAttachment.t),
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [IssueAttachment] by its [id] or null if no such row exists.
  Future<IssueAttachment?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    IssueAttachmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<IssueAttachment>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [IssueAttachment]s in the list and returns the inserted rows.
  ///
  /// The returned [IssueAttachment]s will have their `id` fields set.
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
  Future<List<IssueAttachment>> insert(
    _is.DatabaseSession session,
    List<IssueAttachment> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<IssueAttachment>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [IssueAttachment] and returns the inserted row.
  ///
  /// The returned [IssueAttachment] will have its `id` field set.
  Future<IssueAttachment> insertRow(
    _is.DatabaseSession session,
    IssueAttachment row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<IssueAttachment>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [IssueAttachment]s in the list and returns the resulting rows.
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
  /// The returned [IssueAttachment]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueAttachment>> upsert(
    _is.DatabaseSession session,
    List<IssueAttachment> rows, {
    required _is.ColumnSelections<IssueAttachmentTable> conflictColumns,
    _is.ColumnSelections<IssueAttachmentTable>? updateColumns,
    _is.WhereExpressionBuilder<IssueAttachmentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<IssueAttachment>(
      rows,
      conflictColumns: conflictColumns(IssueAttachment.t),
      updateColumns: updateColumns?.call(IssueAttachment.t),
      updateWhere: updateWhere?.call(IssueAttachment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [IssueAttachment] and returns the resulting row.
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
  /// The returned [IssueAttachment] will have its `id` field set.
  Future<IssueAttachment?> upsertRow(
    _is.DatabaseSession session,
    IssueAttachment row, {
    required _is.ColumnSelections<IssueAttachmentTable> conflictColumns,
    _is.ColumnSelections<IssueAttachmentTable>? updateColumns,
    _is.WhereExpressionBuilder<IssueAttachmentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<IssueAttachment>(
      row,
      conflictColumns: conflictColumns(IssueAttachment.t),
      updateColumns: updateColumns?.call(IssueAttachment.t),
      updateWhere: updateWhere?.call(IssueAttachment.t),
      transaction: transaction,
    );
  }

  /// Updates all [IssueAttachment]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueAttachment>> update(
    _is.DatabaseSession session,
    List<IssueAttachment> rows, {
    _is.ColumnSelections<IssueAttachmentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<IssueAttachment>(
      rows,
      columns: columns?.call(IssueAttachment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [IssueAttachment]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<IssueAttachment> updateRow(
    _is.DatabaseSession session,
    IssueAttachment row, {
    _is.ColumnSelections<IssueAttachmentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<IssueAttachment>(
      row,
      columns: columns?.call(IssueAttachment.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IssueAttachment] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<IssueAttachment?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<IssueAttachmentUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<IssueAttachment>(
      id,
      columnValues: columnValues(IssueAttachment.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [IssueAttachment]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IssueAttachment>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<IssueAttachmentUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<IssueAttachmentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<IssueAttachment>(
      columnValues: columnValues(IssueAttachment.t.updateTable),
      where: where(IssueAttachment.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [IssueAttachment]s in the list and returns the deleted rows.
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
  Future<List<IssueAttachment>> delete(
    _is.DatabaseSession session,
    List<IssueAttachment> rows, {
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<IssueAttachment>(
      rows,
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [IssueAttachment].
  Future<IssueAttachment> deleteRow(
    _is.DatabaseSession session,
    IssueAttachment row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<IssueAttachment>(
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
  Future<List<IssueAttachment>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IssueAttachmentTable> where,
    _is.OrderByBuilder<IssueAttachmentTable>? orderBy,
    _is.OrderByListBuilder<IssueAttachmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<IssueAttachment>(
      where: where(IssueAttachment.t),
      orderBy: orderBy?.call(IssueAttachment.t),
      orderByList: orderByList?.call(IssueAttachment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IssueAttachmentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<IssueAttachment>(
      where: where?.call(IssueAttachment.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [IssueAttachment] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IssueAttachmentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<IssueAttachment>(
      where: where(IssueAttachment.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class IssueAttachmentAttachRowRepository {
  const IssueAttachmentAttachRowRepository._();

  /// Creates a relation between the given [IssueAttachment] and [AuthUser]
  /// by setting the [IssueAttachment]'s foreign key `uploaderId` to refer to the [AuthUser].
  Future<void> uploader(
    _is.DatabaseSession session,
    IssueAttachment issueAttachment,
    _iacs.AuthUser uploader, {
    _is.Transaction? transaction,
  }) async {
    if (issueAttachment.id == null) {
      throw ArgumentError.notNull('issueAttachment.id');
    }
    if (uploader.id == null) {
      throw ArgumentError.notNull('uploader.id');
    }

    var $issueAttachment = issueAttachment.copyWith(uploaderId: uploader.id);
    await session.db.updateRow<IssueAttachment>(
      $issueAttachment,
      columns: [IssueAttachment.t.uploaderId],
      transaction: transaction,
    );
  }
}

class IssueAttachmentDetachRowRepository {
  const IssueAttachmentDetachRowRepository._();

  /// Detaches the relation between this [IssueAttachment] and the [AuthUser] set in `uploader`
  /// by setting the [IssueAttachment]'s foreign key `uploaderId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> uploader(
    _is.DatabaseSession session,
    IssueAttachment issueAttachment, {
    _is.Transaction? transaction,
  }) async {
    if (issueAttachment.id == null) {
      throw ArgumentError.notNull('issueAttachment.id');
    }

    var $issueAttachment = issueAttachment.copyWith(uploaderId: null);
    await session.db.updateRow<IssueAttachment>(
      $issueAttachment,
      columns: [IssueAttachment.t.uploaderId],
      transaction: transaction,
    );
  }
}
