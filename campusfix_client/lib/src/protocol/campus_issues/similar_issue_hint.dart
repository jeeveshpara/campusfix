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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class SimilarIssueHint
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SimilarIssueHint._({
    required this.issueId,
    required this.title,
    required this.location,
    required this.status,
    required this.upvoteCount,
    required this.createdAt,
  });

  factory SimilarIssueHint({
    required int issueId,
    required String title,
    required String location,
    required String status,
    required int upvoteCount,
    required DateTime createdAt,
  }) = _SimilarIssueHintImpl;

  factory SimilarIssueHint.fromJson(Map<String, dynamic> jsonSerialization) {
    return SimilarIssueHint(
      issueId: jsonSerialization['issueId'] as int,
      title: jsonSerialization['title'] as String,
      location: jsonSerialization['location'] as String,
      status: jsonSerialization['status'] as String,
      upvoteCount: jsonSerialization['upvoteCount'] as int,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int issueId;

  String title;

  String location;

  String status;

  int upvoteCount;

  DateTime createdAt;

  /// Returns a shallow copy of this [SimilarIssueHint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SimilarIssueHint copyWith({
    int? issueId,
    String? title,
    String? location,
    String? status,
    int? upvoteCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SimilarIssueHint',
      'issueId': issueId,
      'title': title,
      'location': location,
      'status': status,
      'upvoteCount': upvoteCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SimilarIssueHint',
      'issueId': issueId,
      'title': title,
      'location': location,
      'status': status,
      'upvoteCount': upvoteCount,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SimilarIssueHintImpl extends SimilarIssueHint {
  _SimilarIssueHintImpl({
    required int issueId,
    required String title,
    required String location,
    required String status,
    required int upvoteCount,
    required DateTime createdAt,
  }) : super._(
         issueId: issueId,
         title: title,
         location: location,
         status: status,
         upvoteCount: upvoteCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SimilarIssueHint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SimilarIssueHint copyWith({
    int? issueId,
    String? title,
    String? location,
    String? status,
    int? upvoteCount,
    DateTime? createdAt,
  }) {
    return SimilarIssueHint(
      issueId: issueId ?? this.issueId,
      title: title ?? this.title,
      location: location ?? this.location,
      status: status ?? this.status,
      upvoteCount: upvoteCount ?? this.upvoteCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
