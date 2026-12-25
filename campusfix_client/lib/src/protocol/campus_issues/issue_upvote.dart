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
import 'package:campusfix_client/src/protocol/protocol.dart' as _iwem53fa;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../campus_issues/campus_issue.dart' as _iyu5dlgq;

abstract class IssueUpvote
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  IssueUpvote._({
    this.id,
    required this.issueId,
    this.issue,
    required this.userId,
    this.user,
    required this.createdAt,
  });

  factory IssueUpvote({
    int? id,
    required int issueId,
    _iyu5dlgq.CampusIssue? issue,
    required _isc.UuidValue userId,
    _iacc.AuthUser? user,
    required DateTime createdAt,
  }) = _IssueUpvoteImpl;

  factory IssueUpvote.fromJson(Map<String, dynamic> jsonSerialization) {
    return IssueUpvote(
      id: jsonSerialization['id'] as int?,
      issueId: jsonSerialization['issueId'] as int,
      issue: jsonSerialization['issue'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iyu5dlgq.CampusIssue>(
              jsonSerialization['issue'],
            ),
      userId: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      user: jsonSerialization['user'] == null
          ? null
          : _iwem53fa.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['user'],
            ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int issueId;

  _iyu5dlgq.CampusIssue? issue;

  _isc.UuidValue userId;

  _iacc.AuthUser? user;

  DateTime createdAt;

  /// Returns a shallow copy of this [IssueUpvote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IssueUpvote copyWith({
    int? id,
    int? issueId,
    _iyu5dlgq.CampusIssue? issue = const _UndefinedIssueUpvote$issue(),
    _isc.UuidValue? userId,
    _iacc.AuthUser? user = const _UndefinedIssueUpvote$user(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IssueUpvote',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (issue != null) 'issue': issue?.toJson(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IssueUpvote',
      if (id != null) 'id': id,
      'issueId': issueId,
      if (issue != null) 'issue': issue?.toJsonForProtocol(),
      'userId': userId.toJson(),
      if (user != null) 'user': user?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedIssueUpvote$issue extends _isc.UndefinedSentinel
    implements _iyu5dlgq.CampusIssue {
  const _UndefinedIssueUpvote$issue();
}

class _UndefinedIssueUpvote$user extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedIssueUpvote$user();
}

class _IssueUpvoteImpl extends IssueUpvote {
  _IssueUpvoteImpl({
    int? id,
    required int issueId,
    _iyu5dlgq.CampusIssue? issue,
    required _isc.UuidValue userId,
    _iacc.AuthUser? user,
    required DateTime createdAt,
  }) : super._(
         id: id,
         issueId: issueId,
         issue: issue,
         userId: userId,
         user: user,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IssueUpvote]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IssueUpvote copyWith({
    Object? id = _Undefined,
    int? issueId,
    _iyu5dlgq.CampusIssue? issue = const _UndefinedIssueUpvote$issue(),
    _isc.UuidValue? userId,
    _iacc.AuthUser? user = const _UndefinedIssueUpvote$user(),
    DateTime? createdAt,
  }) {
    return IssueUpvote(
      id: id is int? ? id : this.id,
      issueId: issueId ?? this.issueId,
      issue: issue is _isc.UndefinedSentinel ? this.issue?.copyWith() : issue,
      userId: userId ?? this.userId,
      user: user is _isc.UndefinedSentinel ? this.user?.copyWith() : user,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
