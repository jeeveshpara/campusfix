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
import 'package:hello_serverpod_client/src/protocol/protocol.dart' as _irfvbxxn;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../campus_issues/complaint_status_history.dart' as _iutmmgcl;

abstract class CampusIssueStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CampusIssueStats._({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.resolved,
    required this.unassigned,
    required this.submittedToday,
    required this.awaitingAttention,
    this.averageResolutionHours,
    required this.byCategory,
    required this.byLocation,
    required this.dailyTrend,
    required this.recentActivity,
  });

  factory CampusIssueStats({
    required int total,
    required int pending,
    required int inProgress,
    required int resolved,
    required int unassigned,
    required int submittedToday,
    required int awaitingAttention,
    double? averageResolutionHours,
    required Map<String, int> byCategory,
    required Map<String, int> byLocation,
    required Map<String, int> dailyTrend,
    required List<_iutmmgcl.ComplaintStatusHistory> recentActivity,
  }) = _CampusIssueStatsImpl;

  factory CampusIssueStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return CampusIssueStats(
      total: jsonSerialization['total'] as int,
      pending: jsonSerialization['pending'] as int,
      inProgress: jsonSerialization['inProgress'] as int,
      resolved: jsonSerialization['resolved'] as int,
      unassigned: jsonSerialization['unassigned'] as int,
      submittedToday: jsonSerialization['submittedToday'] as int,
      awaitingAttention: jsonSerialization['awaitingAttention'] as int,
      averageResolutionHours:
          (jsonSerialization['averageResolutionHours'] as num?)?.toDouble(),
      byCategory: _irfvbxxn.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['byCategory'],
      ),
      byLocation: _irfvbxxn.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['byLocation'],
      ),
      dailyTrend: _irfvbxxn.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['dailyTrend'],
      ),
      recentActivity: _irfvbxxn.Protocol()
          .deserialize<List<_iutmmgcl.ComplaintStatusHistory>>(
            jsonSerialization['recentActivity'],
          ),
    );
  }

  int total;

  int pending;

  int inProgress;

  int resolved;

  int unassigned;

  int submittedToday;

  int awaitingAttention;

  double? averageResolutionHours;

  Map<String, int> byCategory;

  Map<String, int> byLocation;

  Map<String, int> dailyTrend;

  List<_iutmmgcl.ComplaintStatusHistory> recentActivity;

  /// Returns a shallow copy of this [CampusIssueStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CampusIssueStats copyWith({
    int? total,
    int? pending,
    int? inProgress,
    int? resolved,
    int? unassigned,
    int? submittedToday,
    int? awaitingAttention,
    double? averageResolutionHours,
    Map<String, int>? byCategory,
    Map<String, int>? byLocation,
    Map<String, int>? dailyTrend,
    List<_iutmmgcl.ComplaintStatusHistory>? recentActivity,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CampusIssueStats',
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'resolved': resolved,
      'unassigned': unassigned,
      'submittedToday': submittedToday,
      'awaitingAttention': awaitingAttention,
      if (averageResolutionHours != null)
        'averageResolutionHours': averageResolutionHours,
      'byCategory': byCategory.toJson(),
      'byLocation': byLocation.toJson(),
      'dailyTrend': dailyTrend.toJson(),
      'recentActivity': recentActivity.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CampusIssueStats',
      'total': total,
      'pending': pending,
      'inProgress': inProgress,
      'resolved': resolved,
      'unassigned': unassigned,
      'submittedToday': submittedToday,
      'awaitingAttention': awaitingAttention,
      if (averageResolutionHours != null)
        'averageResolutionHours': averageResolutionHours,
      'byCategory': byCategory.toJson(),
      'byLocation': byLocation.toJson(),
      'dailyTrend': dailyTrend.toJson(),
      'recentActivity': recentActivity.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CampusIssueStatsImpl extends CampusIssueStats {
  _CampusIssueStatsImpl({
    required int total,
    required int pending,
    required int inProgress,
    required int resolved,
    required int unassigned,
    required int submittedToday,
    required int awaitingAttention,
    double? averageResolutionHours,
    required Map<String, int> byCategory,
    required Map<String, int> byLocation,
    required Map<String, int> dailyTrend,
    required List<_iutmmgcl.ComplaintStatusHistory> recentActivity,
  }) : super._(
         total: total,
         pending: pending,
         inProgress: inProgress,
         resolved: resolved,
         unassigned: unassigned,
         submittedToday: submittedToday,
         awaitingAttention: awaitingAttention,
         averageResolutionHours: averageResolutionHours,
         byCategory: byCategory,
         byLocation: byLocation,
         dailyTrend: dailyTrend,
         recentActivity: recentActivity,
       );

  /// Returns a shallow copy of this [CampusIssueStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CampusIssueStats copyWith({
    int? total,
    int? pending,
    int? inProgress,
    int? resolved,
    int? unassigned,
    int? submittedToday,
    int? awaitingAttention,
    Object? averageResolutionHours = _Undefined,
    Map<String, int>? byCategory,
    Map<String, int>? byLocation,
    Map<String, int>? dailyTrend,
    List<_iutmmgcl.ComplaintStatusHistory>? recentActivity,
  }) {
    return CampusIssueStats(
      total: total ?? this.total,
      pending: pending ?? this.pending,
      inProgress: inProgress ?? this.inProgress,
      resolved: resolved ?? this.resolved,
      unassigned: unassigned ?? this.unassigned,
      submittedToday: submittedToday ?? this.submittedToday,
      awaitingAttention: awaitingAttention ?? this.awaitingAttention,
      averageResolutionHours: averageResolutionHours is double?
          ? averageResolutionHours
          : this.averageResolutionHours,
      byCategory:
          byCategory ??
          this.byCategory.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      byLocation:
          byLocation ??
          this.byLocation.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      dailyTrend:
          dailyTrend ??
          this.dailyTrend.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      recentActivity:
          recentActivity ??
          this.recentActivity.map((e0) => e0.copyWith()).toList(),
    );
  }
}
