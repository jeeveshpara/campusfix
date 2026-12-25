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
import '../organizations/organization.dart' as _imqecrcy;

abstract class CampusDepartment
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CampusDepartment._({
    this.id,
    this.organizationId,
    this.organization,
    required this.code,
    required this.name,
    this.description,
    required this.defaultCategories,
    required this.isActive,
    required this.createdAt,
  });

  factory CampusDepartment({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String code,
    required String name,
    String? description,
    required String defaultCategories,
    required bool isActive,
    required DateTime createdAt,
  }) = _CampusDepartmentImpl;

  factory CampusDepartment.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusDepartment(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      defaultCategories: jsonSerialization['defaultCategories'] as String,
      isActive: _is.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = CampusDepartmentTable();

  static const db = CampusDepartmentRepository._();

  @override
  int? id;

  int? organizationId;

  _imqecrcy.Organization? organization;

  String code;

  String name;

  String? description;

  String defaultCategories;

  bool isActive;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CampusDepartment]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CampusDepartment copyWith({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusDepartment$organization(),
    String? code,
    String? name,
    String? description,
    String? defaultCategories,
    bool? isActive,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusDepartment',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
      'code': code,
      'name': name,
      if (description != null) 'description': description,
      'defaultCategories': defaultCategories,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusDepartment',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      'code': code,
      'name': name,
      if (description != null) 'description': description,
      'defaultCategories': defaultCategories,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
    };
  }

  static CampusDepartmentInclude include({
    _imqecrcy.OrganizationInclude? organization,
  }) {
    return CampusDepartmentInclude._(organization: organization);
  }

  static CampusDepartmentIncludeList includeList({
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    CampusDepartmentInclude? include,
  }) {
    return CampusDepartmentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedCampusDepartment$organization extends _is.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedCampusDepartment$organization();
}

class _CampusDepartmentImpl extends CampusDepartment {
  _CampusDepartmentImpl({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    required String code,
    required String name,
    String? description,
    required String defaultCategories,
    required bool isActive,
    required DateTime createdAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organization: organization,
         code: code,
         name: name,
         description: description,
         defaultCategories: defaultCategories,
         isActive: isActive,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CampusDepartment]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CampusDepartment copyWith({
    Object? id = _Undefined,
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedCampusDepartment$organization(),
    String? code,
    String? name,
    Object? description = _Undefined,
    String? defaultCategories,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return CampusDepartment(
      id: id is int? ? id : this.id,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _is.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      defaultCategories: defaultCategories ?? this.defaultCategories,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CampusDepartmentUpdateTable
    extends _is.UpdateTable<CampusDepartmentTable> {
  CampusDepartmentUpdateTable(super.table);

  _is.ColumnValue<int, int> organizationId(int? value) => _is.ColumnValue(
    table.organizationId,
    value,
  );

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> defaultCategories(String value) =>
      _is.ColumnValue(
        table.defaultCategories,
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
}

class CampusDepartmentTable extends _is.Table<int?> {
  CampusDepartmentTable({super.tableRelation})
    : super(tableName: 'campus_department') {
    updateTable = CampusDepartmentUpdateTable(this);
    organizationId = _is.ColumnInt(
      'organizationId',
      this,
    );
    code = _is.ColumnString(
      'code',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    defaultCategories = _is.ColumnString(
      'defaultCategories',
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
  }

  late final CampusDepartmentUpdateTable updateTable;

  late final _is.ColumnInt organizationId;

  _imqecrcy.OrganizationTable? _organization;

  late final _is.ColumnString code;

  late final _is.ColumnString name;

  late final _is.ColumnString description;

  late final _is.ColumnString defaultCategories;

  late final _is.ColumnBool isActive;

  late final _is.ColumnDateTime createdAt;

  _imqecrcy.OrganizationTable get organization {
    if (_organization != null) return _organization!;
    _organization = _is.createRelationTable(
      relationFieldName: 'organization',
      field: CampusDepartment.t.organizationId,
      foreignField: _imqecrcy.Organization.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _imqecrcy.OrganizationTable(tableRelation: foreignTableRelation),
    );
    return _organization!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    code,
    name,
    description,
    defaultCategories,
    isActive,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'organization') {
      return organization;
    }
    return null;
  }
}

class CampusDepartmentInclude extends _is.IncludeObject {
  CampusDepartmentInclude._({_imqecrcy.OrganizationInclude? organization}) {
    _organization = organization;
  }

  _imqecrcy.OrganizationInclude? _organization;

  @override
  Map<String, _is.Include?> get includes => {'organization': _organization};

  @override
  _is.Table<int?> get table => CampusDepartment.t;
}

class CampusDepartmentIncludeList extends _is.IncludeList {
  CampusDepartmentIncludeList._({
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CampusDepartment.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CampusDepartment.t;
}

class CampusDepartmentRepository {
  const CampusDepartmentRepository._();

  final attachRow = const CampusDepartmentAttachRowRepository._();

  final detachRow = const CampusDepartmentDetachRowRepository._();

  /// Returns a list of [CampusDepartment]s matching the given query parameters.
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
  Future<List<CampusDepartment>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    _is.Transaction? transaction,
    CampusDepartmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CampusDepartment>(
      where: where?.call(CampusDepartment.t),
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CampusDepartment]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CampusDepartment.t`.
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
  _ida.Stream<List<CampusDepartment>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    CampusDepartmentInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CampusDepartment>(
      where: where?.call(CampusDepartment.t),
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CampusDepartment] matching the given query parameters.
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
  Future<CampusDepartment?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    int? offset,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    _is.Transaction? transaction,
    CampusDepartmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CampusDepartment>(
      where: where?.call(CampusDepartment.t),
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CampusDepartment] by its [id] or null if no such row exists.
  Future<CampusDepartment?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    CampusDepartmentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CampusDepartment>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CampusDepartment]s in the list and returns the inserted rows.
  ///
  /// The returned [CampusDepartment]s will have their `id` fields set.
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
  Future<List<CampusDepartment>> insert(
    _is.DatabaseSession session,
    List<CampusDepartment> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CampusDepartment>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CampusDepartment] and returns the inserted row.
  ///
  /// The returned [CampusDepartment] will have its `id` field set.
  Future<CampusDepartment> insertRow(
    _is.DatabaseSession session,
    CampusDepartment row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CampusDepartment>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CampusDepartment]s in the list and returns the resulting rows.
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
  /// The returned [CampusDepartment]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusDepartment>> upsert(
    _is.DatabaseSession session,
    List<CampusDepartment> rows, {
    required _is.ColumnSelections<CampusDepartmentTable> conflictColumns,
    _is.ColumnSelections<CampusDepartmentTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusDepartmentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CampusDepartment>(
      rows,
      conflictColumns: conflictColumns(CampusDepartment.t),
      updateColumns: updateColumns?.call(CampusDepartment.t),
      updateWhere: updateWhere?.call(CampusDepartment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CampusDepartment] and returns the resulting row.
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
  /// The returned [CampusDepartment] will have its `id` field set.
  Future<CampusDepartment?> upsertRow(
    _is.DatabaseSession session,
    CampusDepartment row, {
    required _is.ColumnSelections<CampusDepartmentTable> conflictColumns,
    _is.ColumnSelections<CampusDepartmentTable>? updateColumns,
    _is.WhereExpressionBuilder<CampusDepartmentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CampusDepartment>(
      row,
      conflictColumns: conflictColumns(CampusDepartment.t),
      updateColumns: updateColumns?.call(CampusDepartment.t),
      updateWhere: updateWhere?.call(CampusDepartment.t),
      transaction: transaction,
    );
  }

  /// Updates all [CampusDepartment]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusDepartment>> update(
    _is.DatabaseSession session,
    List<CampusDepartment> rows, {
    _is.ColumnSelections<CampusDepartmentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CampusDepartment>(
      rows,
      columns: columns?.call(CampusDepartment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CampusDepartment]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CampusDepartment> updateRow(
    _is.DatabaseSession session,
    CampusDepartment row, {
    _is.ColumnSelections<CampusDepartmentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CampusDepartment>(
      row,
      columns: columns?.call(CampusDepartment.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CampusDepartment] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CampusDepartment?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CampusDepartmentUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CampusDepartment>(
      id,
      columnValues: columnValues(CampusDepartment.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CampusDepartment]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CampusDepartment>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CampusDepartmentUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CampusDepartmentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CampusDepartment>(
      columnValues: columnValues(CampusDepartment.t.updateTable),
      where: where(CampusDepartment.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CampusDepartment]s in the list and returns the deleted rows.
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
  Future<List<CampusDepartment>> delete(
    _is.DatabaseSession session,
    List<CampusDepartment> rows, {
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CampusDepartment>(
      rows,
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CampusDepartment].
  Future<CampusDepartment> deleteRow(
    _is.DatabaseSession session,
    CampusDepartment row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CampusDepartment>(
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
  Future<List<CampusDepartment>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusDepartmentTable> where,
    _is.OrderByBuilder<CampusDepartmentTable>? orderBy,
    _is.OrderByListBuilder<CampusDepartmentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CampusDepartment>(
      where: where(CampusDepartment.t),
      orderBy: orderBy?.call(CampusDepartment.t),
      orderByList: orderByList?.call(CampusDepartment.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CampusDepartmentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CampusDepartment>(
      where: where?.call(CampusDepartment.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CampusDepartment] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CampusDepartmentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CampusDepartment>(
      where: where(CampusDepartment.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CampusDepartmentAttachRowRepository {
  const CampusDepartmentAttachRowRepository._();

  /// Creates a relation between the given [CampusDepartment] and [Organization]
  /// by setting the [CampusDepartment]'s foreign key `organizationId` to refer to the [Organization].
  Future<void> organization(
    _is.DatabaseSession session,
    CampusDepartment campusDepartment,
    _imqecrcy.Organization organization, {
    _is.Transaction? transaction,
  }) async {
    if (campusDepartment.id == null) {
      throw ArgumentError.notNull('campusDepartment.id');
    }
    if (organization.id == null) {
      throw ArgumentError.notNull('organization.id');
    }

    var $campusDepartment = campusDepartment.copyWith(
      organizationId: organization.id,
    );
    await session.db.updateRow<CampusDepartment>(
      $campusDepartment,
      columns: [CampusDepartment.t.organizationId],
      transaction: transaction,
    );
  }
}

class CampusDepartmentDetachRowRepository {
  const CampusDepartmentDetachRowRepository._();

  /// Detaches the relation between this [CampusDepartment] and the [Organization] set in `organization`
  /// by setting the [CampusDepartment]'s foreign key `organizationId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> organization(
    _is.DatabaseSession session,
    CampusDepartment campusDepartment, {
    _is.Transaction? transaction,
  }) async {
    if (campusDepartment.id == null) {
      throw ArgumentError.notNull('campusDepartment.id');
    }

    var $campusDepartment = campusDepartment.copyWith(organizationId: null);
    await session.db.updateRow<CampusDepartment>(
      $campusDepartment,
      columns: [CampusDepartment.t.organizationId],
      transaction: transaction,
    );
  }
}
