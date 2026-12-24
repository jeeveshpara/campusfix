/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:hello_serverpod_server/src/generated/campus_issues/campus_issue.dart'
    as _itfgevkm;
import 'package:hello_serverpod_server/src/generated/campus_issues/campus_user_profile.dart'
    as _ip0cbdnc;
import 'package:hello_serverpod_server/src/generated/ideas/idea.dart'
    as _iuxbenx8;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'campus_issues/admin_issue_page.dart' as _ieu9ne00;
import 'campus_issues/admin_issue_row.dart' as _iz6t4ir0;
import 'campus_issues/campus_issue.dart' as _ieytros6;
import 'campus_issues/campus_issue_detail.dart' as _it9qlzrh;
import 'campus_issues/campus_issue_exception.dart' as _ie81ygiq;
import 'campus_issues/campus_issue_stats.dart' as _i59h0kaq;
import 'campus_issues/campus_user_profile.dart' as _i8x8y3h6;
import 'campus_issues/complaint_status_history.dart' as _ip480o3z;
import 'ideas/idea.dart' as _it64ixt2;
export 'campus_issues/admin_issue_page.dart';
export 'campus_issues/admin_issue_row.dart';
export 'campus_issues/campus_issue.dart';
export 'campus_issues/campus_issue_detail.dart';
export 'campus_issues/campus_issue_exception.dart';
export 'campus_issues/campus_issue_stats.dart';
export 'campus_issues/campus_user_profile.dart';
export 'campus_issues/complaint_status_history.dart';
export 'ideas/idea.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ieu9ne00.AdminIssuePage>,
          _is.getType<_iz6t4ir0.AdminIssueRow>,
          _is.getType<_ieytros6.CampusIssue>,
          _is.getType<_it9qlzrh.CampusIssueDetail>,
          _is.getType<_ie81ygiq.CampusIssueException>,
          _is.getType<_i59h0kaq.CampusIssueStats>,
          _is.getType<_i8x8y3h6.CampusUserProfile>,
          _is.getType<_ip480o3z.ComplaintStatusHistory>,
          _is.getType<_it64ixt2.Idea>,
          _is.getType<_ieu9ne00.AdminIssuePage?>,
          _is.getType<_iz6t4ir0.AdminIssueRow?>,
          _is.getType<_ieytros6.CampusIssue?>,
          _is.getType<_it9qlzrh.CampusIssueDetail?>,
          _is.getType<_ie81ygiq.CampusIssueException?>,
          _is.getType<_i59h0kaq.CampusIssueStats?>,
          _is.getType<_i8x8y3h6.CampusUserProfile?>,
          _is.getType<_ip480o3z.ComplaintStatusHistory?>,
          _is.getType<_it64ixt2.Idea?>,
          _is.getType<List<_iz6t4ir0.AdminIssueRow>>,
          _is.getType<List<_ip480o3z.ComplaintStatusHistory>>,
          _is.getType<Map<String, int>>,
          _is.getType<List<_ip0cbdnc.CampusUserProfile>>,
          _is.getType<List<_itfgevkm.CampusIssue>>,
          _is.getType<List<_iuxbenx8.Idea>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AdminIssuePage',
          'AdminIssueRow',
          'CampusIssue',
          'CampusIssueDetail',
          'CampusIssueException',
          'CampusIssueStats',
          'CampusUserProfile',
          'ComplaintStatusHistory',
          'Idea',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'campus_issue',
      dartName: 'CampusIssue',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'location',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'studentId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'assignedAdminId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'resolutionRemarks',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'resolvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deletedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deletedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_issue_fk_0',
          columns: ['studentId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_issue_fk_1',
          columns: ['assignedAdminId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_issue_fk_2',
          columns: ['deletedBy'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'campus_issue_student_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_assigned_admin_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'assignedAdminId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_category_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'category',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_created_at_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_deleted_at_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deletedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'complaint_status_history',
      dartName: 'ComplaintStatusHistory',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'issueId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'previousStatus',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'newStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'updatedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedByName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'remarks',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'changedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'complaint_status_history_fk_0',
          columns: ['issueId'],
          referenceTable: 'campus_issue',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'complaint_status_history_issue_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'issueId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'changedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'idea',
      dartName: 'Idea',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ieu9ne00.AdminIssuePage) {
      return _ieu9ne00.AdminIssuePage.fromJson(data) as T;
    }
    if (t == _iz6t4ir0.AdminIssueRow) {
      return _iz6t4ir0.AdminIssueRow.fromJson(data) as T;
    }
    if (t == _ieytros6.CampusIssue) {
      return _ieytros6.CampusIssue.fromJson(data) as T;
    }
    if (t == _it9qlzrh.CampusIssueDetail) {
      return _it9qlzrh.CampusIssueDetail.fromJson(data) as T;
    }
    if (t == _ie81ygiq.CampusIssueException) {
      return _ie81ygiq.CampusIssueException.fromJson(data) as T;
    }
    if (t == _i59h0kaq.CampusIssueStats) {
      return _i59h0kaq.CampusIssueStats.fromJson(data) as T;
    }
    if (t == _i8x8y3h6.CampusUserProfile) {
      return _i8x8y3h6.CampusUserProfile.fromJson(data) as T;
    }
    if (t == _ip480o3z.ComplaintStatusHistory) {
      return _ip480o3z.ComplaintStatusHistory.fromJson(data) as T;
    }
    if (t == _it64ixt2.Idea) {
      return _it64ixt2.Idea.fromJson(data) as T;
    }
    if (t == _is.getType<_ieu9ne00.AdminIssuePage?>()) {
      return (data != null ? _ieu9ne00.AdminIssuePage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz6t4ir0.AdminIssueRow?>()) {
      return (data != null ? _iz6t4ir0.AdminIssueRow.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ieytros6.CampusIssue?>()) {
      return (data != null ? _ieytros6.CampusIssue.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_it9qlzrh.CampusIssueDetail?>()) {
      return (data != null ? _it9qlzrh.CampusIssueDetail.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ie81ygiq.CampusIssueException?>()) {
      return (data != null
              ? _ie81ygiq.CampusIssueException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i59h0kaq.CampusIssueStats?>()) {
      return (data != null ? _i59h0kaq.CampusIssueStats.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8x8y3h6.CampusUserProfile?>()) {
      return (data != null ? _i8x8y3h6.CampusUserProfile.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ip480o3z.ComplaintStatusHistory?>()) {
      return (data != null
              ? _ip480o3z.ComplaintStatusHistory.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == List<_iz6t4ir0.AdminIssueRow>) {
      return (data as List)
              .map((e) => deserialize<_iz6t4ir0.AdminIssueRow>(e))
              .toList()
          as T;
    }
    if (t == List<_ip480o3z.ComplaintStatusHistory>) {
      return (data as List)
              .map((e) => deserialize<_ip480o3z.ComplaintStatusHistory>(e))
              .toList()
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<_ip0cbdnc.CampusUserProfile>) {
      return (data as List)
              .map((e) => deserialize<_ip0cbdnc.CampusUserProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_itfgevkm.CampusIssue>) {
      return (data as List)
              .map((e) => deserialize<_itfgevkm.CampusIssue>(e))
              .toList()
          as T;
    }
    if (t == List<_iuxbenx8.Idea>) {
      return (data as List).map((e) => deserialize<_iuxbenx8.Idea>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ieu9ne00.AdminIssuePage => 'AdminIssuePage',
      _iz6t4ir0.AdminIssueRow => 'AdminIssueRow',
      _ieytros6.CampusIssue => 'CampusIssue',
      _it9qlzrh.CampusIssueDetail => 'CampusIssueDetail',
      _ie81ygiq.CampusIssueException => 'CampusIssueException',
      _i59h0kaq.CampusIssueStats => 'CampusIssueStats',
      _i8x8y3h6.CampusUserProfile => 'CampusUserProfile',
      _ip480o3z.ComplaintStatusHistory => 'ComplaintStatusHistory',
      _it64ixt2.Idea => 'Idea',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'hello_serverpod.',
        '',
      );
    }

    switch (data) {
      case _ieu9ne00.AdminIssuePage():
        return 'AdminIssuePage';
      case _iz6t4ir0.AdminIssueRow():
        return 'AdminIssueRow';
      case _ieytros6.CampusIssue():
        return 'CampusIssue';
      case _it9qlzrh.CampusIssueDetail():
        return 'CampusIssueDetail';
      case _ie81ygiq.CampusIssueException():
        return 'CampusIssueException';
      case _i59h0kaq.CampusIssueStats():
        return 'CampusIssueStats';
      case _i8x8y3h6.CampusUserProfile():
        return 'CampusUserProfile';
      case _ip480o3z.ComplaintStatusHistory():
        return 'ComplaintStatusHistory';
      case _it64ixt2.Idea():
        return 'Idea';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AdminIssuePage') {
      return deserialize<_ieu9ne00.AdminIssuePage>(data['data']);
    }
    if (dataClassName == 'AdminIssueRow') {
      return deserialize<_iz6t4ir0.AdminIssueRow>(data['data']);
    }
    if (dataClassName == 'CampusIssue') {
      return deserialize<_ieytros6.CampusIssue>(data['data']);
    }
    if (dataClassName == 'CampusIssueDetail') {
      return deserialize<_it9qlzrh.CampusIssueDetail>(data['data']);
    }
    if (dataClassName == 'CampusIssueException') {
      return deserialize<_ie81ygiq.CampusIssueException>(data['data']);
    }
    if (dataClassName == 'CampusIssueStats') {
      return deserialize<_i59h0kaq.CampusIssueStats>(data['data']);
    }
    if (dataClassName == 'CampusUserProfile') {
      return deserialize<_i8x8y3h6.CampusUserProfile>(data['data']);
    }
    if (dataClassName == 'ComplaintStatusHistory') {
      return deserialize<_ip480o3z.ComplaintStatusHistory>(data['data']);
    }
    if (dataClassName == 'Idea') {
      return deserialize<_it64ixt2.Idea>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('hello_serverpod', this);
    _iacs.Protocol().registerHostProtocol('hello_serverpod', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ieytros6.CampusIssue:
        return _ieytros6.CampusIssue.t;
      case _ip480o3z.ComplaintStatusHistory:
        return _ip480o3z.ComplaintStatusHistory.t;
      case _it64ixt2.Idea:
        return _it64ixt2.Idea.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'hello_serverpod';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
