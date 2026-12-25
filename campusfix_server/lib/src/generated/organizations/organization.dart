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

abstract class Organization
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Organization._({
    this.id,
    required this.name,
    required this.slug,
    this.allowedEmailDomains,
    required this.requireDomainMatch,
    required this.autoVerifyAllowedDomains,
    this.categoriesJson,
    this.buildingsJson,
    this.adminEmailsJson,
    this.primaryColorHex,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  factory Organization({
    int? id,
    required String name,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    required bool autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    required bool isActive,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _OrganizationImpl;

  factory Organization.fromJson(Map<String, dynamic> jsonSerialization) {
    return Organization(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      allowedEmailDomains: jsonSerialization['allowedEmailDomains'] as String?,
      requireDomainMatch: _is.BoolJsonExtension.fromJson(
        jsonSerialization['requireDomainMatch'],
      ),
      autoVerifyAllowedDomains: _is.BoolJsonExtension.fromJson(
        jsonSerialization['autoVerifyAllowedDomains'],
      ),
      categoriesJson: jsonSerialization['categoriesJson'] as String?,
      buildingsJson: jsonSerialization['buildingsJson'] as String?,
      adminEmailsJson: jsonSerialization['adminEmailsJson'] as String?,
      primaryColorHex: jsonSerialization['primaryColorHex'] as String?,
      isActive: _is.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = OrganizationTable();

  static const db = OrganizationRepository._();

  @override
  int? id;

  String name;

  String slug;

  String? allowedEmailDomains;

  bool requireDomainMatch;

  bool autoVerifyAllowedDomains;

  String? categoriesJson;

  String? buildingsJson;

  String? adminEmailsJson;

  String? primaryColorHex;

  bool isActive;

  DateTime createdAt;

  DateTime? updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Organization]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Organization copyWith({
    int? id,
    String? name,
    String? slug,
    String? allowedEmailDomains,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Organization',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (allowedEmailDomains != null)
        'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      if (categoriesJson != null) 'categoriesJson': categoriesJson,
      if (buildingsJson != null) 'buildingsJson': buildingsJson,
      if (adminEmailsJson != null) 'adminEmailsJson': adminEmailsJson,
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Organization',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      if (allowedEmailDomains != null)
        'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      if (categoriesJson != null) 'categoriesJson': categoriesJson,
      if (buildingsJson != null) 'buildingsJson': buildingsJson,
      if (adminEmailsJson != null) 'adminEmailsJson': adminEmailsJson,
      if (primaryColorHex != null) 'primaryColorHex': primaryColorHex,
      'isActive': isActive,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  static OrganizationInclude include() {
    return OrganizationInclude._();
  }

  static OrganizationIncludeList includeList({
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    OrganizationInclude? include,
  }) {
    return OrganizationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OrganizationImpl extends Organization {
  _OrganizationImpl({
    int? id,
    required String name,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    required bool autoVerifyAllowedDomains,
    String? categoriesJson,
    String? buildingsJson,
    String? adminEmailsJson,
    String? primaryColorHex,
    required bool isActive,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         allowedEmailDomains: allowedEmailDomains,
         requireDomainMatch: requireDomainMatch,
         autoVerifyAllowedDomains: autoVerifyAllowedDomains,
         categoriesJson: categoriesJson,
         buildingsJson: buildingsJson,
         adminEmailsJson: adminEmailsJson,
         primaryColorHex: primaryColorHex,
         isActive: isActive,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Organization]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Organization copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    Object? allowedEmailDomains = _Undefined,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    Object? categoriesJson = _Undefined,
    Object? buildingsJson = _Undefined,
    Object? adminEmailsJson = _Undefined,
    Object? primaryColorHex = _Undefined,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt = const _is.$UndefinedDateTime(),
  }) {
    return Organization(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      allowedEmailDomains: allowedEmailDomains is String?
          ? allowedEmailDomains
          : this.allowedEmailDomains,
      requireDomainMatch: requireDomainMatch ?? this.requireDomainMatch,
      autoVerifyAllowedDomains:
          autoVerifyAllowedDomains ?? this.autoVerifyAllowedDomains,
      categoriesJson: categoriesJson is String?
          ? categoriesJson
          : this.categoriesJson,
      buildingsJson: buildingsJson is String?
          ? buildingsJson
          : this.buildingsJson,
      adminEmailsJson: adminEmailsJson is String?
          ? adminEmailsJson
          : this.adminEmailsJson,
      primaryColorHex: primaryColorHex is String?
          ? primaryColorHex
          : this.primaryColorHex,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt is _is.UndefinedSentinel
          ? this.updatedAt
          : updatedAt,
    );
  }
}

class OrganizationUpdateTable extends _is.UpdateTable<OrganizationTable> {
  OrganizationUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> slug(String value) => _is.ColumnValue(
    table.slug,
    value,
  );

  _is.ColumnValue<String, String> allowedEmailDomains(String? value) =>
      _is.ColumnValue(
        table.allowedEmailDomains,
        value,
      );

  _is.ColumnValue<bool, bool> requireDomainMatch(bool value) => _is.ColumnValue(
    table.requireDomainMatch,
    value,
  );

  _is.ColumnValue<bool, bool> autoVerifyAllowedDomains(bool value) =>
      _is.ColumnValue(
        table.autoVerifyAllowedDomains,
        value,
      );

  _is.ColumnValue<String, String> categoriesJson(String? value) =>
      _is.ColumnValue(
        table.categoriesJson,
        value,
      );

  _is.ColumnValue<String, String> buildingsJson(String? value) =>
      _is.ColumnValue(
        table.buildingsJson,
        value,
      );

  _is.ColumnValue<String, String> adminEmailsJson(String? value) =>
      _is.ColumnValue(
        table.adminEmailsJson,
        value,
      );

  _is.ColumnValue<String, String> primaryColorHex(String? value) =>
      _is.ColumnValue(
        table.primaryColorHex,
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

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class OrganizationTable extends _is.Table<int?> {
  OrganizationTable({super.tableRelation}) : super(tableName: 'organization') {
    updateTable = OrganizationUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    slug = _is.ColumnString(
      'slug',
      this,
    );
    allowedEmailDomains = _is.ColumnString(
      'allowedEmailDomains',
      this,
    );
    requireDomainMatch = _is.ColumnBool(
      'requireDomainMatch',
      this,
    );
    autoVerifyAllowedDomains = _is.ColumnBool(
      'autoVerifyAllowedDomains',
      this,
    );
    categoriesJson = _is.ColumnString(
      'categoriesJson',
      this,
    );
    buildingsJson = _is.ColumnString(
      'buildingsJson',
      this,
    );
    adminEmailsJson = _is.ColumnString(
      'adminEmailsJson',
      this,
    );
    primaryColorHex = _is.ColumnString(
      'primaryColorHex',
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

  late final OrganizationUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString slug;

  late final _is.ColumnString allowedEmailDomains;

  late final _is.ColumnBool requireDomainMatch;

  late final _is.ColumnBool autoVerifyAllowedDomains;

  late final _is.ColumnString categoriesJson;

  late final _is.ColumnString buildingsJson;

  late final _is.ColumnString adminEmailsJson;

  late final _is.ColumnString primaryColorHex;

  late final _is.ColumnBool isActive;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    slug,
    allowedEmailDomains,
    requireDomainMatch,
    autoVerifyAllowedDomains,
    categoriesJson,
    buildingsJson,
    adminEmailsJson,
    primaryColorHex,
    isActive,
    createdAt,
    updatedAt,
  ];
}

class OrganizationInclude extends _is.IncludeObject {
  OrganizationInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Organization.t;
}

class OrganizationIncludeList extends _is.IncludeList {
  OrganizationIncludeList._({
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Organization.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Organization.t;
}

class OrganizationRepository {
  const OrganizationRepository._();

  /// Returns a list of [Organization]s matching the given query parameters.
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
  Future<List<Organization>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Organization>(
      where: where?.call(Organization.t),
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Organization]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Organization.t`.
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
  _ida.Stream<List<Organization>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Organization>(
      where: where?.call(Organization.t),
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Organization] matching the given query parameters.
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
  Future<Organization?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    int? offset,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Organization>(
      where: where?.call(Organization.t),
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Organization] by its [id] or null if no such row exists.
  Future<Organization?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Organization>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Organization]s in the list and returns the inserted rows.
  ///
  /// The returned [Organization]s will have their `id` fields set.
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
  Future<List<Organization>> insert(
    _is.DatabaseSession session,
    List<Organization> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Organization>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Organization] and returns the inserted row.
  ///
  /// The returned [Organization] will have its `id` field set.
  Future<Organization> insertRow(
    _is.DatabaseSession session,
    Organization row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Organization>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Organization]s in the list and returns the resulting rows.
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
  /// The returned [Organization]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Organization>> upsert(
    _is.DatabaseSession session,
    List<Organization> rows, {
    required _is.ColumnSelections<OrganizationTable> conflictColumns,
    _is.ColumnSelections<OrganizationTable>? updateColumns,
    _is.WhereExpressionBuilder<OrganizationTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Organization>(
      rows,
      conflictColumns: conflictColumns(Organization.t),
      updateColumns: updateColumns?.call(Organization.t),
      updateWhere: updateWhere?.call(Organization.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Organization] and returns the resulting row.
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
  /// The returned [Organization] will have its `id` field set.
  Future<Organization?> upsertRow(
    _is.DatabaseSession session,
    Organization row, {
    required _is.ColumnSelections<OrganizationTable> conflictColumns,
    _is.ColumnSelections<OrganizationTable>? updateColumns,
    _is.WhereExpressionBuilder<OrganizationTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Organization>(
      row,
      conflictColumns: conflictColumns(Organization.t),
      updateColumns: updateColumns?.call(Organization.t),
      updateWhere: updateWhere?.call(Organization.t),
      transaction: transaction,
    );
  }

  /// Updates all [Organization]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Organization>> update(
    _is.DatabaseSession session,
    List<Organization> rows, {
    _is.ColumnSelections<OrganizationTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Organization>(
      rows,
      columns: columns?.call(Organization.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Organization]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Organization> updateRow(
    _is.DatabaseSession session,
    Organization row, {
    _is.ColumnSelections<OrganizationTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Organization>(
      row,
      columns: columns?.call(Organization.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Organization] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Organization?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<OrganizationUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Organization>(
      id,
      columnValues: columnValues(Organization.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Organization]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Organization>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OrganizationUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OrganizationTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Organization>(
      columnValues: columnValues(Organization.t.updateTable),
      where: where(Organization.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Organization]s in the list and returns the deleted rows.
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
  Future<List<Organization>> delete(
    _is.DatabaseSession session,
    List<Organization> rows, {
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Organization>(
      rows,
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Organization].
  Future<Organization> deleteRow(
    _is.DatabaseSession session,
    Organization row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Organization>(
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
  Future<List<Organization>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrganizationTable> where,
    _is.OrderByBuilder<OrganizationTable>? orderBy,
    _is.OrderByListBuilder<OrganizationTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Organization>(
      where: where(Organization.t),
      orderBy: orderBy?.call(Organization.t),
      orderByList: orderByList?.call(Organization.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OrganizationTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Organization>(
      where: where?.call(Organization.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Organization] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OrganizationTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Organization>(
      where: where(Organization.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
