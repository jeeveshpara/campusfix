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
import '../organizations/organization.dart' as _imqecrcy;

abstract class RoleAuditLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RoleAuditLog._({
    this.id,
    this.organizationId,
    this.organization,
    this.actorUserId,
    this.actor,
    required this.actorDisplayName,
    this.targetUserId,
    this.target,
    required this.targetDisplayName,
    required this.action,
    this.previousValue,
    this.newValue,
    this.reason,
    required this.createdAt,
  });

  factory RoleAuditLog({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    _is.UuidValue? actorUserId,
    _iacs.AuthUser? actor,
    required String actorDisplayName,
    _is.UuidValue? targetUserId,
    _iacs.AuthUser? target,
    required String targetDisplayName,
    required String action,
    String? previousValue,
    String? newValue,
    String? reason,
    required DateTime createdAt,
  }) = _RoleAuditLogImpl;

  factory RoleAuditLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoleAuditLog(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as int?,
      organization: jsonSerialization['organization'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_imqecrcy.Organization>(
              jsonSerialization['organization'],
            ),
      actorUserId: jsonSerialization['actorUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['actorUserId'],
            ),
      actor: jsonSerialization['actor'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['actor'],
            ),
      actorDisplayName: jsonSerialization['actorDisplayName'] as String,
      targetUserId: jsonSerialization['targetUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['targetUserId'],
            ),
      target: jsonSerialization['target'] == null
          ? null
          : _ihd7ouaa.Protocol().deserialize<_iacs.AuthUser>(
              jsonSerialization['target'],
            ),
      targetDisplayName: jsonSerialization['targetDisplayName'] as String,
      action: jsonSerialization['action'] as String,
      previousValue: jsonSerialization['previousValue'] as String?,
      newValue: jsonSerialization['newValue'] as String?,
      reason: jsonSerialization['reason'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = RoleAuditLogTable();

  static const db = RoleAuditLogRepository._();

  @override
  int? id;

  int? organizationId;

  _imqecrcy.Organization? organization;

  _is.UuidValue? actorUserId;

  _iacs.AuthUser? actor;

  String actorDisplayName;

  _is.UuidValue? targetUserId;

  _iacs.AuthUser? target;

  String targetDisplayName;

  String action;

  String? previousValue;

  String? newValue;

  String? reason;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RoleAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoleAuditLog copyWith({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization =
        const _UndefinedRoleAuditLog$organization(),
    _is.UuidValue? actorUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? actor = const _UndefinedRoleAuditLog$actor(),
    String? actorDisplayName,
    _is.UuidValue? targetUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? target = const _UndefinedRoleAuditLog$actor(),
    String? targetDisplayName,
    String? action,
    String? previousValue,
    String? newValue,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoleAuditLog',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null) 'organization': organization?.toJson(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actor != null) 'actor': actor?.toJson(),
      'actorDisplayName': actorDisplayName,
      if (targetUserId != null) 'targetUserId': targetUserId?.toJson(),
      if (target != null) 'target': target?.toJson(),
      'targetDisplayName': targetDisplayName,
      'action': action,
      if (previousValue != null) 'previousValue': previousValue,
      if (newValue != null) 'newValue': newValue,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoleAuditLog',
      if (id != null) 'id': id,
      if (organizationId != null) 'organizationId': organizationId,
      if (organization != null)
        'organization': organization?.toJsonForProtocol(),
      if (actorUserId != null) 'actorUserId': actorUserId?.toJson(),
      if (actor != null) 'actor': actor?.toJson(),
      'actorDisplayName': actorDisplayName,
      if (targetUserId != null) 'targetUserId': targetUserId?.toJson(),
      if (target != null) 'target': target?.toJson(),
      'targetDisplayName': targetDisplayName,
      'action': action,
      if (previousValue != null) 'previousValue': previousValue,
      if (newValue != null) 'newValue': newValue,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  static RoleAuditLogInclude include({
    _imqecrcy.OrganizationInclude? organization,
    _iacs.AuthUserInclude? actor,
    _iacs.AuthUserInclude? target,
  }) {
    return RoleAuditLogInclude._(
      organization: organization,
      actor: actor,
      target: target,
    );
  }

  static RoleAuditLogIncludeList includeList({
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    RoleAuditLogInclude? include,
  }) {
    return RoleAuditLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoleAuditLog$organization extends _is.UndefinedSentinel
    implements _imqecrcy.Organization {
  const _UndefinedRoleAuditLog$organization();
}

class _UndefinedRoleAuditLog$actor extends _is.UndefinedSentinel
    implements _iacs.AuthUser {
  const _UndefinedRoleAuditLog$actor();
}

class _RoleAuditLogImpl extends RoleAuditLog {
  _RoleAuditLogImpl({
    int? id,
    int? organizationId,
    _imqecrcy.Organization? organization,
    _is.UuidValue? actorUserId,
    _iacs.AuthUser? actor,
    required String actorDisplayName,
    _is.UuidValue? targetUserId,
    _iacs.AuthUser? target,
    required String targetDisplayName,
    required String action,
    String? previousValue,
    String? newValue,
    String? reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organization: organization,
         actorUserId: actorUserId,
         actor: actor,
         actorDisplayName: actorDisplayName,
         targetUserId: targetUserId,
         target: target,
         targetDisplayName: targetDisplayName,
         action: action,
         previousValue: previousValue,
         newValue: newValue,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [RoleAuditLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoleAuditLog copyWith({
    Object? id = _Undefined,
    Object? organizationId = _Undefined,
    _imqecrcy.Organization? organization =
        const _UndefinedRoleAuditLog$organization(),
    _is.UuidValue? actorUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? actor = const _UndefinedRoleAuditLog$actor(),
    String? actorDisplayName,
    _is.UuidValue? targetUserId = const _is.$UndefinedUuidValue(),
    _iacs.AuthUser? target = const _UndefinedRoleAuditLog$actor(),
    String? targetDisplayName,
    String? action,
    Object? previousValue = _Undefined,
    Object? newValue = _Undefined,
    Object? reason = _Undefined,
    DateTime? createdAt,
  }) {
    return RoleAuditLog(
      id: id is int? ? id : this.id,
      organizationId: organizationId is int?
          ? organizationId
          : this.organizationId,
      organization: organization is _is.UndefinedSentinel
          ? this.organization?.copyWith()
          : organization,
      actorUserId: actorUserId is _is.UndefinedSentinel
          ? this.actorUserId
          : actorUserId,
      actor: actor is _is.UndefinedSentinel ? this.actor?.copyWith() : actor,
      actorDisplayName: actorDisplayName ?? this.actorDisplayName,
      targetUserId: targetUserId is _is.UndefinedSentinel
          ? this.targetUserId
          : targetUserId,
      target: target is _is.UndefinedSentinel
          ? this.target?.copyWith()
          : target,
      targetDisplayName: targetDisplayName ?? this.targetDisplayName,
      action: action ?? this.action,
      previousValue: previousValue is String?
          ? previousValue
          : this.previousValue,
      newValue: newValue is String? ? newValue : this.newValue,
      reason: reason is String? ? reason : this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class RoleAuditLogUpdateTable extends _is.UpdateTable<RoleAuditLogTable> {
  RoleAuditLogUpdateTable(super.table);

  _is.ColumnValue<int, int> organizationId(int? value) => _is.ColumnValue(
    table.organizationId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> actorUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.actorUserId,
    value,
  );

  _is.ColumnValue<String, String> actorDisplayName(String value) =>
      _is.ColumnValue(
        table.actorDisplayName,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> targetUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.targetUserId,
    value,
  );

  _is.ColumnValue<String, String> targetDisplayName(String value) =>
      _is.ColumnValue(
        table.targetDisplayName,
        value,
      );

  _is.ColumnValue<String, String> action(String value) => _is.ColumnValue(
    table.action,
    value,
  );

  _is.ColumnValue<String, String> previousValue(String? value) =>
      _is.ColumnValue(
        table.previousValue,
        value,
      );

  _is.ColumnValue<String, String> newValue(String? value) => _is.ColumnValue(
    table.newValue,
    value,
  );

  _is.ColumnValue<String, String> reason(String? value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class RoleAuditLogTable extends _is.Table<int?> {
  RoleAuditLogTable({super.tableRelation})
    : super(tableName: 'role_audit_log') {
    updateTable = RoleAuditLogUpdateTable(this);
    organizationId = _is.ColumnInt(
      'organizationId',
      this,
    );
    actorUserId = _is.ColumnUuid(
      'actorUserId',
      this,
    );
    actorDisplayName = _is.ColumnString(
      'actorDisplayName',
      this,
    );
    targetUserId = _is.ColumnUuid(
      'targetUserId',
      this,
    );
    targetDisplayName = _is.ColumnString(
      'targetDisplayName',
      this,
    );
    action = _is.ColumnString(
      'action',
      this,
    );
    previousValue = _is.ColumnString(
      'previousValue',
      this,
    );
    newValue = _is.ColumnString(
      'newValue',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final RoleAuditLogUpdateTable updateTable;

  late final _is.ColumnInt organizationId;

  _imqecrcy.OrganizationTable? _organization;

  late final _is.ColumnUuid actorUserId;

  _iacs.AuthUserTable? _actor;

  late final _is.ColumnString actorDisplayName;

  late final _is.ColumnUuid targetUserId;

  _iacs.AuthUserTable? _target;

  late final _is.ColumnString targetDisplayName;

  late final _is.ColumnString action;

  late final _is.ColumnString previousValue;

  late final _is.ColumnString newValue;

  late final _is.ColumnString reason;

  late final _is.ColumnDateTime createdAt;

  _imqecrcy.OrganizationTable get organization {
    if (_organization != null) return _organization!;
    _organization = _is.createRelationTable(
      relationFieldName: 'organization',
      field: RoleAuditLog.t.organizationId,
      foreignField: _imqecrcy.Organization.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _imqecrcy.OrganizationTable(tableRelation: foreignTableRelation),
    );
    return _organization!;
  }

  _iacs.AuthUserTable get actor {
    if (_actor != null) return _actor!;
    _actor = _is.createRelationTable(
      relationFieldName: 'actor',
      field: RoleAuditLog.t.actorUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _actor!;
  }

  _iacs.AuthUserTable get target {
    if (_target != null) return _target!;
    _target = _is.createRelationTable(
      relationFieldName: 'target',
      field: RoleAuditLog.t.targetUserId,
      foreignField: _iacs.AuthUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iacs.AuthUserTable(tableRelation: foreignTableRelation),
    );
    return _target!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    actorUserId,
    actorDisplayName,
    targetUserId,
    targetDisplayName,
    action,
    previousValue,
    newValue,
    reason,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'organization') {
      return organization;
    }
    if (relationField == 'actor') {
      return actor;
    }
    if (relationField == 'target') {
      return target;
    }
    return null;
  }
}

class RoleAuditLogInclude extends _is.IncludeObject {
  RoleAuditLogInclude._({
    _imqecrcy.OrganizationInclude? organization,
    _iacs.AuthUserInclude? actor,
    _iacs.AuthUserInclude? target,
  }) {
    _organization = organization;
    _actor = actor;
    _target = target;
  }

  _imqecrcy.OrganizationInclude? _organization;

  _iacs.AuthUserInclude? _actor;

  _iacs.AuthUserInclude? _target;

  @override
  Map<String, _is.Include?> get includes => {
    'organization': _organization,
    'actor': _actor,
    'target': _target,
  };

  @override
  _is.Table<int?> get table => RoleAuditLog.t;
}

class RoleAuditLogIncludeList extends _is.IncludeList {
  RoleAuditLogIncludeList._({
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RoleAuditLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RoleAuditLog.t;
}

class RoleAuditLogRepository {
  const RoleAuditLogRepository._();

  final attachRow = const RoleAuditLogAttachRowRepository._();

  final detachRow = const RoleAuditLogDetachRowRepository._();

  /// Returns a list of [RoleAuditLog]s matching the given query parameters.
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
  Future<List<RoleAuditLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    RoleAuditLogInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RoleAuditLog>(
      where: where?.call(RoleAuditLog.t),
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RoleAuditLog]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RoleAuditLog.t`.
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
  _ida.Stream<List<RoleAuditLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    RoleAuditLogInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RoleAuditLog>(
      where: where?.call(RoleAuditLog.t),
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RoleAuditLog] matching the given query parameters.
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
  Future<RoleAuditLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    int? offset,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    RoleAuditLogInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RoleAuditLog>(
      where: where?.call(RoleAuditLog.t),
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RoleAuditLog] by its [id] or null if no such row exists.
  Future<RoleAuditLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    RoleAuditLogInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RoleAuditLog>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RoleAuditLog]s in the list and returns the inserted rows.
  ///
  /// The returned [RoleAuditLog]s will have their `id` fields set.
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
  Future<List<RoleAuditLog>> insert(
    _is.DatabaseSession session,
    List<RoleAuditLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RoleAuditLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RoleAuditLog] and returns the inserted row.
  ///
  /// The returned [RoleAuditLog] will have its `id` field set.
  Future<RoleAuditLog> insertRow(
    _is.DatabaseSession session,
    RoleAuditLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RoleAuditLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RoleAuditLog]s in the list and returns the resulting rows.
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
  /// The returned [RoleAuditLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoleAuditLog>> upsert(
    _is.DatabaseSession session,
    List<RoleAuditLog> rows, {
    required _is.ColumnSelections<RoleAuditLogTable> conflictColumns,
    _is.ColumnSelections<RoleAuditLogTable>? updateColumns,
    _is.WhereExpressionBuilder<RoleAuditLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RoleAuditLog>(
      rows,
      conflictColumns: conflictColumns(RoleAuditLog.t),
      updateColumns: updateColumns?.call(RoleAuditLog.t),
      updateWhere: updateWhere?.call(RoleAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RoleAuditLog] and returns the resulting row.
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
  /// The returned [RoleAuditLog] will have its `id` field set.
  Future<RoleAuditLog?> upsertRow(
    _is.DatabaseSession session,
    RoleAuditLog row, {
    required _is.ColumnSelections<RoleAuditLogTable> conflictColumns,
    _is.ColumnSelections<RoleAuditLogTable>? updateColumns,
    _is.WhereExpressionBuilder<RoleAuditLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RoleAuditLog>(
      row,
      conflictColumns: conflictColumns(RoleAuditLog.t),
      updateColumns: updateColumns?.call(RoleAuditLog.t),
      updateWhere: updateWhere?.call(RoleAuditLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [RoleAuditLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoleAuditLog>> update(
    _is.DatabaseSession session,
    List<RoleAuditLog> rows, {
    _is.ColumnSelections<RoleAuditLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RoleAuditLog>(
      rows,
      columns: columns?.call(RoleAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RoleAuditLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RoleAuditLog> updateRow(
    _is.DatabaseSession session,
    RoleAuditLog row, {
    _is.ColumnSelections<RoleAuditLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RoleAuditLog>(
      row,
      columns: columns?.call(RoleAuditLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RoleAuditLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RoleAuditLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoleAuditLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RoleAuditLog>(
      id,
      columnValues: columnValues(RoleAuditLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RoleAuditLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoleAuditLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoleAuditLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoleAuditLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RoleAuditLog>(
      columnValues: columnValues(RoleAuditLog.t.updateTable),
      where: where(RoleAuditLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RoleAuditLog]s in the list and returns the deleted rows.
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
  Future<List<RoleAuditLog>> delete(
    _is.DatabaseSession session,
    List<RoleAuditLog> rows, {
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RoleAuditLog>(
      rows,
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RoleAuditLog].
  Future<RoleAuditLog> deleteRow(
    _is.DatabaseSession session,
    RoleAuditLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RoleAuditLog>(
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
  Future<List<RoleAuditLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoleAuditLogTable> where,
    _is.OrderByBuilder<RoleAuditLogTable>? orderBy,
    _is.OrderByListBuilder<RoleAuditLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RoleAuditLog>(
      where: where(RoleAuditLog.t),
      orderBy: orderBy?.call(RoleAuditLog.t),
      orderByList: orderByList?.call(RoleAuditLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoleAuditLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RoleAuditLog>(
      where: where?.call(RoleAuditLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RoleAuditLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoleAuditLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RoleAuditLog>(
      where: where(RoleAuditLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class RoleAuditLogAttachRowRepository {
  const RoleAuditLogAttachRowRepository._();

  /// Creates a relation between the given [RoleAuditLog] and [Organization]
  /// by setting the [RoleAuditLog]'s foreign key `organizationId` to refer to the [Organization].
  Future<void> organization(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog,
    _imqecrcy.Organization organization, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }
    if (organization.id == null) {
      throw ArgumentError.notNull('organization.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(organizationId: organization.id);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.organizationId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RoleAuditLog] and [AuthUser]
  /// by setting the [RoleAuditLog]'s foreign key `actorUserId` to refer to the [AuthUser].
  Future<void> actor(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog,
    _iacs.AuthUser actor, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }
    if (actor.id == null) {
      throw ArgumentError.notNull('actor.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(actorUserId: actor.id);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.actorUserId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [RoleAuditLog] and [AuthUser]
  /// by setting the [RoleAuditLog]'s foreign key `targetUserId` to refer to the [AuthUser].
  Future<void> target(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog,
    _iacs.AuthUser target, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }
    if (target.id == null) {
      throw ArgumentError.notNull('target.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(targetUserId: target.id);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.targetUserId],
      transaction: transaction,
    );
  }
}

class RoleAuditLogDetachRowRepository {
  const RoleAuditLogDetachRowRepository._();

  /// Detaches the relation between this [RoleAuditLog] and the [Organization] set in `organization`
  /// by setting the [RoleAuditLog]'s foreign key `organizationId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> organization(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(organizationId: null);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.organizationId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [RoleAuditLog] and the [AuthUser] set in `actor`
  /// by setting the [RoleAuditLog]'s foreign key `actorUserId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> actor(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(actorUserId: null);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.actorUserId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [RoleAuditLog] and the [AuthUser] set in `target`
  /// by setting the [RoleAuditLog]'s foreign key `targetUserId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> target(
    _is.DatabaseSession session,
    RoleAuditLog roleAuditLog, {
    _is.Transaction? transaction,
  }) async {
    if (roleAuditLog.id == null) {
      throw ArgumentError.notNull('roleAuditLog.id');
    }

    var $roleAuditLog = roleAuditLog.copyWith(targetUserId: null);
    await session.db.updateRow<RoleAuditLog>(
      $roleAuditLog,
      columns: [RoleAuditLog.t.targetUserId],
      transaction: transaction,
    );
  }
}
