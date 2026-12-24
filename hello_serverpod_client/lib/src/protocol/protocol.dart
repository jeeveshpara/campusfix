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
import 'package:hello_serverpod_client/src/protocol/campus_issues/campus_issue.dart'
    as _i1au6o95;
import 'package:hello_serverpod_client/src/protocol/campus_issues/campus_user_profile.dart'
    as _i37wlhj1;
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ieu9ne00.AdminIssuePage>,
          _isc.getType<_iz6t4ir0.AdminIssueRow>,
          _isc.getType<_ieytros6.CampusIssue>,
          _isc.getType<_it9qlzrh.CampusIssueDetail>,
          _isc.getType<_ie81ygiq.CampusIssueException>,
          _isc.getType<_i59h0kaq.CampusIssueStats>,
          _isc.getType<_i8x8y3h6.CampusUserProfile>,
          _isc.getType<_ip480o3z.ComplaintStatusHistory>,
          _isc.getType<_it64ixt2.Idea>,
          _isc.getType<_ieu9ne00.AdminIssuePage?>,
          _isc.getType<_iz6t4ir0.AdminIssueRow?>,
          _isc.getType<_ieytros6.CampusIssue?>,
          _isc.getType<_it9qlzrh.CampusIssueDetail?>,
          _isc.getType<_ie81ygiq.CampusIssueException?>,
          _isc.getType<_i59h0kaq.CampusIssueStats?>,
          _isc.getType<_i8x8y3h6.CampusUserProfile?>,
          _isc.getType<_ip480o3z.ComplaintStatusHistory?>,
          _isc.getType<_it64ixt2.Idea?>,
          _isc.getType<List<_iz6t4ir0.AdminIssueRow>>,
          _isc.getType<List<_ip480o3z.ComplaintStatusHistory>>,
          _isc.getType<Map<String, int>>,
          _isc.getType<List<_i37wlhj1.CampusUserProfile>>,
          _isc.getType<List<_i1au6o95.CampusIssue>>,
          _isc.getType<List<_iygbz4re.Idea>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_ieu9ne00.AdminIssuePage?>()) {
      return (data != null ? _ieu9ne00.AdminIssuePage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz6t4ir0.AdminIssueRow?>()) {
      return (data != null ? _iz6t4ir0.AdminIssueRow.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ieytros6.CampusIssue?>()) {
      return (data != null ? _ieytros6.CampusIssue.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it9qlzrh.CampusIssueDetail?>()) {
      return (data != null ? _it9qlzrh.CampusIssueDetail.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ie81ygiq.CampusIssueException?>()) {
      return (data != null
              ? _ie81ygiq.CampusIssueException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i59h0kaq.CampusIssueStats?>()) {
      return (data != null ? _i59h0kaq.CampusIssueStats.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8x8y3h6.CampusUserProfile?>()) {
      return (data != null ? _i8x8y3h6.CampusUserProfile.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ip480o3z.ComplaintStatusHistory?>()) {
      return (data != null
              ? _ip480o3z.ComplaintStatusHistory.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_it64ixt2.Idea?>()) {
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
    if (t == List<_i37wlhj1.CampusUserProfile>) {
      return (data as List)
              .map((e) => deserialize<_i37wlhj1.CampusUserProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_i1au6o95.CampusIssue>) {
      return (data as List)
              .map((e) => deserialize<_i1au6o95.CampusIssue>(e))
              .toList()
          as T;
    }
    if (t == List<_iygbz4re.Idea>) {
      return (data as List).map((e) => deserialize<_iygbz4re.Idea>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('hello_serverpod', this);
    _iacc.Protocol().registerHostProtocol('hello_serverpod', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
