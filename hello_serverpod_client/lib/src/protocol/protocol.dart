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
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'campus_issues/campus_issue.dart' as _ieytros6;
import 'ideas/idea.dart' as _it64ixt2;
export 'campus_issues/campus_issue.dart';
export 'ideas/idea.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ieytros6.CampusIssue>,
          _isc.getType<_it64ixt2.Idea>,
          _isc.getType<_ieytros6.CampusIssue?>,
          _isc.getType<_it64ixt2.Idea?>,
          _isc.getType<List<_i1au6o95.CampusIssue>>,
          _isc.getType<List<_iygbz4re.Idea>>,
        ],
        modules: const [],
        classNames: const [
          'CampusIssue',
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

    if (t == _ieytros6.CampusIssue) {
      return _ieytros6.CampusIssue.fromJson(data) as T;
    }
    if (t == _it64ixt2.Idea) {
      return _it64ixt2.Idea.fromJson(data) as T;
    }
    if (t == _isc.getType<_ieytros6.CampusIssue?>()) {
      return (data != null ? _ieytros6.CampusIssue.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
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
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ieytros6.CampusIssue => 'CampusIssue',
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
      case _ieytros6.CampusIssue():
        return 'CampusIssue';
      case _it64ixt2.Idea():
        return 'Idea';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'CampusIssue') {
      return deserialize<_ieytros6.CampusIssue>(data['data']);
    }
    if (dataClassName == 'Idea') {
      return deserialize<_it64ixt2.Idea>(data['data']);
    }
    return super.deserializeByClassName(data);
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
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
