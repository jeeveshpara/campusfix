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
import 'package:campusfix_client/src/protocol/auth/role_audit_log.dart'
    as _ij48c5ym;
import 'package:campusfix_client/src/protocol/campus_issues/campus_department.dart'
    as _i9ykpppj;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue.dart'
    as _ixu0xthh;
import 'package:campusfix_client/src/protocol/campus_issues/campus_user_profile.dart'
    as _i8xexyi8;
import 'package:campusfix_client/src/protocol/campus_issues/issue_attachment.dart'
    as _izsj65mf;
import 'package:campusfix_client/src/protocol/campus_issues/similar_issue_hint.dart'
    as _ichqjx4b;
import 'package:campusfix_client/src/protocol/campus_issues/sla_policy.dart'
    as _iwh0sfac;
import 'package:campusfix_client/src/protocol/ideas/idea.dart' as _i4mk3fat;
import 'package:campusfix_client/src/protocol/organizations/organization.dart'
    as _ivmvwl31;
import 'package:campusfix_client/src/protocol/organizations/tenant_public_config.dart'
    as _iqzhvvzk;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'auth/campus_user_metadata.dart' as _i6meya0m;
import 'auth/role_audit_log.dart' as _iv2jdu52;
import 'campus_issues/admin_issue_page.dart' as _ieu9ne00;
import 'campus_issues/admin_issue_row.dart' as _iz6t4ir0;
import 'campus_issues/attachment_upload_request.dart' as _i1egk63e;
import 'campus_issues/campus_department.dart' as _iyfyhba5;
import 'campus_issues/campus_issue.dart' as _ieytros6;
import 'campus_issues/campus_issue_detail.dart' as _it9qlzrh;
import 'campus_issues/campus_issue_exception.dart' as _ie81ygiq;
import 'campus_issues/campus_issue_stats.dart' as _i59h0kaq;
import 'campus_issues/campus_user_profile.dart' as _i8x8y3h6;
import 'campus_issues/complaint_status_history.dart' as _ip480o3z;
import 'campus_issues/issue_attachment.dart' as _ihbexxxg;
import 'campus_issues/issue_upvote.dart' as _iytazxe7;
import 'campus_issues/similar_issue_hint.dart' as _irz2fk6x;
import 'campus_issues/sla_policy.dart' as _i3p0ebrz;
import 'ideas/idea.dart' as _it64ixt2;
import 'notifications/campus_issue_event.dart' as _iu4huodx;
import 'notifications/user_device_token.dart' as _itao0csx;
import 'notifications/user_notification_preference.dart' as _iswl6sxc;
import 'organizations/organization.dart' as _is19qswt;
import 'organizations/organization_member.dart' as _igq9z9en;
import 'organizations/tenant_public_config.dart' as _i7xju4l4;
export 'auth/campus_user_metadata.dart';
export 'auth/role_audit_log.dart';
export 'campus_issues/admin_issue_page.dart';
export 'campus_issues/admin_issue_row.dart';
export 'campus_issues/attachment_upload_request.dart';
export 'campus_issues/campus_department.dart';
export 'campus_issues/campus_issue.dart';
export 'campus_issues/campus_issue_detail.dart';
export 'campus_issues/campus_issue_exception.dart';
export 'campus_issues/campus_issue_stats.dart';
export 'campus_issues/campus_user_profile.dart';
export 'campus_issues/complaint_status_history.dart';
export 'campus_issues/issue_attachment.dart';
export 'campus_issues/issue_upvote.dart';
export 'campus_issues/similar_issue_hint.dart';
export 'campus_issues/sla_policy.dart';
export 'ideas/idea.dart';
export 'notifications/campus_issue_event.dart';
export 'notifications/user_device_token.dart';
export 'notifications/user_notification_preference.dart';
export 'organizations/organization.dart';
export 'organizations/organization_member.dart';
export 'organizations/tenant_public_config.dart';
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
          _isc.getType<_i6meya0m.CampusUserMetadata>,
          _isc.getType<_iv2jdu52.RoleAuditLog>,
          _isc.getType<_ieu9ne00.AdminIssuePage>,
          _isc.getType<_iz6t4ir0.AdminIssueRow>,
          _isc.getType<_i1egk63e.AttachmentUploadRequest>,
          _isc.getType<_iyfyhba5.CampusDepartment>,
          _isc.getType<_ieytros6.CampusIssue>,
          _isc.getType<_it9qlzrh.CampusIssueDetail>,
          _isc.getType<_ie81ygiq.CampusIssueException>,
          _isc.getType<_i59h0kaq.CampusIssueStats>,
          _isc.getType<_i8x8y3h6.CampusUserProfile>,
          _isc.getType<_ip480o3z.ComplaintStatusHistory>,
          _isc.getType<_ihbexxxg.IssueAttachment>,
          _isc.getType<_iytazxe7.IssueUpvote>,
          _isc.getType<_irz2fk6x.SimilarIssueHint>,
          _isc.getType<_i3p0ebrz.SlaPolicy>,
          _isc.getType<_it64ixt2.Idea>,
          _isc.getType<_iu4huodx.CampusIssueEvent>,
          _isc.getType<_itao0csx.UserDeviceToken>,
          _isc.getType<_iswl6sxc.UserNotificationPreference>,
          _isc.getType<_is19qswt.Organization>,
          _isc.getType<_igq9z9en.OrganizationMember>,
          _isc.getType<_i7xju4l4.TenantPublicConfig>,
          _isc.getType<_i6meya0m.CampusUserMetadata?>,
          _isc.getType<_iv2jdu52.RoleAuditLog?>,
          _isc.getType<_ieu9ne00.AdminIssuePage?>,
          _isc.getType<_iz6t4ir0.AdminIssueRow?>,
          _isc.getType<_i1egk63e.AttachmentUploadRequest?>,
          _isc.getType<_iyfyhba5.CampusDepartment?>,
          _isc.getType<_ieytros6.CampusIssue?>,
          _isc.getType<_it9qlzrh.CampusIssueDetail?>,
          _isc.getType<_ie81ygiq.CampusIssueException?>,
          _isc.getType<_i59h0kaq.CampusIssueStats?>,
          _isc.getType<_i8x8y3h6.CampusUserProfile?>,
          _isc.getType<_ip480o3z.ComplaintStatusHistory?>,
          _isc.getType<_ihbexxxg.IssueAttachment?>,
          _isc.getType<_iytazxe7.IssueUpvote?>,
          _isc.getType<_irz2fk6x.SimilarIssueHint?>,
          _isc.getType<_i3p0ebrz.SlaPolicy?>,
          _isc.getType<_it64ixt2.Idea?>,
          _isc.getType<_iu4huodx.CampusIssueEvent?>,
          _isc.getType<_itao0csx.UserDeviceToken?>,
          _isc.getType<_iswl6sxc.UserNotificationPreference?>,
          _isc.getType<_is19qswt.Organization?>,
          _isc.getType<_igq9z9en.OrganizationMember?>,
          _isc.getType<_i7xju4l4.TenantPublicConfig?>,
          _isc.getType<List<_iz6t4ir0.AdminIssueRow>>,
          _isc.getType<List<_ip480o3z.ComplaintStatusHistory>>,
          _isc.getType<List<_ihbexxxg.IssueAttachment>>,
          _isc.getType<List<_ihbexxxg.IssueAttachment>?>,
          _isc.getType<Map<String, int>>,
          _isc.getType<Map<String, int>?>,
          _isc.getType<List<String>>,
          _isc.getType<List<String>>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_i8xexyi8.CampusUserProfile>>,
          _isc.getType<List<_ij48c5ym.RoleAuditLog>>,
          _isc.getType<List<_izsj65mf.IssueAttachment>>,
          _isc.getType<List<_ichqjx4b.SimilarIssueHint>>,
          _isc.getType<List<_ixu0xthh.CampusIssue>>,
          _isc.getType<List<_i9ykpppj.CampusDepartment>>,
          _isc.getType<List<_iwh0sfac.SlaPolicy>>,
          _isc.getType<List<_i4mk3fat.Idea>>,
          _isc.getType<List<_iqzhvvzk.TenantPublicConfig>>,
          _isc.getType<List<_ivmvwl31.Organization>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'CampusUserMetadata',
          'RoleAuditLog',
          'AdminIssuePage',
          'AdminIssueRow',
          'AttachmentUploadRequest',
          'CampusDepartment',
          'CampusIssue',
          'CampusIssueDetail',
          'CampusIssueException',
          'CampusIssueStats',
          'CampusUserProfile',
          'ComplaintStatusHistory',
          'IssueAttachment',
          'IssueUpvote',
          'SimilarIssueHint',
          'SlaPolicy',
          'Idea',
          'CampusIssueEvent',
          'UserDeviceToken',
          'UserNotificationPreference',
          'Organization',
          'OrganizationMember',
          'TenantPublicConfig',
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

    if (t == _i6meya0m.CampusUserMetadata) {
      return _i6meya0m.CampusUserMetadata.fromJson(data) as T;
    }
    if (t == _iv2jdu52.RoleAuditLog) {
      return _iv2jdu52.RoleAuditLog.fromJson(data) as T;
    }
    if (t == _ieu9ne00.AdminIssuePage) {
      return _ieu9ne00.AdminIssuePage.fromJson(data) as T;
    }
    if (t == _iz6t4ir0.AdminIssueRow) {
      return _iz6t4ir0.AdminIssueRow.fromJson(data) as T;
    }
    if (t == _i1egk63e.AttachmentUploadRequest) {
      return _i1egk63e.AttachmentUploadRequest.fromJson(data) as T;
    }
    if (t == _iyfyhba5.CampusDepartment) {
      return _iyfyhba5.CampusDepartment.fromJson(data) as T;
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
    if (t == _ihbexxxg.IssueAttachment) {
      return _ihbexxxg.IssueAttachment.fromJson(data) as T;
    }
    if (t == _iytazxe7.IssueUpvote) {
      return _iytazxe7.IssueUpvote.fromJson(data) as T;
    }
    if (t == _irz2fk6x.SimilarIssueHint) {
      return _irz2fk6x.SimilarIssueHint.fromJson(data) as T;
    }
    if (t == _i3p0ebrz.SlaPolicy) {
      return _i3p0ebrz.SlaPolicy.fromJson(data) as T;
    }
    if (t == _it64ixt2.Idea) {
      return _it64ixt2.Idea.fromJson(data) as T;
    }
    if (t == _iu4huodx.CampusIssueEvent) {
      return _iu4huodx.CampusIssueEvent.fromJson(data) as T;
    }
    if (t == _itao0csx.UserDeviceToken) {
      return _itao0csx.UserDeviceToken.fromJson(data) as T;
    }
    if (t == _iswl6sxc.UserNotificationPreference) {
      return _iswl6sxc.UserNotificationPreference.fromJson(data) as T;
    }
    if (t == _is19qswt.Organization) {
      return _is19qswt.Organization.fromJson(data) as T;
    }
    if (t == _igq9z9en.OrganizationMember) {
      return _igq9z9en.OrganizationMember.fromJson(data) as T;
    }
    if (t == _i7xju4l4.TenantPublicConfig) {
      return _i7xju4l4.TenantPublicConfig.fromJson(data) as T;
    }
    if (t == _isc.getType<_i6meya0m.CampusUserMetadata?>()) {
      return (data != null ? _i6meya0m.CampusUserMetadata.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iv2jdu52.RoleAuditLog?>()) {
      return (data != null ? _iv2jdu52.RoleAuditLog.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieu9ne00.AdminIssuePage?>()) {
      return (data != null ? _ieu9ne00.AdminIssuePage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz6t4ir0.AdminIssueRow?>()) {
      return (data != null ? _iz6t4ir0.AdminIssueRow.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1egk63e.AttachmentUploadRequest?>()) {
      return (data != null
              ? _i1egk63e.AttachmentUploadRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iyfyhba5.CampusDepartment?>()) {
      return (data != null ? _iyfyhba5.CampusDepartment.fromJson(data) : null)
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
    if (t == _isc.getType<_ihbexxxg.IssueAttachment?>()) {
      return (data != null ? _ihbexxxg.IssueAttachment.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iytazxe7.IssueUpvote?>()) {
      return (data != null ? _iytazxe7.IssueUpvote.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irz2fk6x.SimilarIssueHint?>()) {
      return (data != null ? _irz2fk6x.SimilarIssueHint.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i3p0ebrz.SlaPolicy?>()) {
      return (data != null ? _i3p0ebrz.SlaPolicy.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iu4huodx.CampusIssueEvent?>()) {
      return (data != null ? _iu4huodx.CampusIssueEvent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_itao0csx.UserDeviceToken?>()) {
      return (data != null ? _itao0csx.UserDeviceToken.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iswl6sxc.UserNotificationPreference?>()) {
      return (data != null
              ? _iswl6sxc.UserNotificationPreference.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_is19qswt.Organization?>()) {
      return (data != null ? _is19qswt.Organization.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igq9z9en.OrganizationMember?>()) {
      return (data != null ? _igq9z9en.OrganizationMember.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i7xju4l4.TenantPublicConfig?>()) {
      return (data != null ? _i7xju4l4.TenantPublicConfig.fromJson(data) : null)
          as T;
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
    if (t == List<_ihbexxxg.IssueAttachment>) {
      return (data as List)
              .map((e) => deserialize<_ihbexxxg.IssueAttachment>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ihbexxxg.IssueAttachment>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ihbexxxg.IssueAttachment>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == _isc.getType<Map<String, int>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<int>(v)),
                )
              : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i8xexyi8.CampusUserProfile>) {
      return (data as List)
              .map((e) => deserialize<_i8xexyi8.CampusUserProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_ij48c5ym.RoleAuditLog>) {
      return (data as List)
              .map((e) => deserialize<_ij48c5ym.RoleAuditLog>(e))
              .toList()
          as T;
    }
    if (t == List<_izsj65mf.IssueAttachment>) {
      return (data as List)
              .map((e) => deserialize<_izsj65mf.IssueAttachment>(e))
              .toList()
          as T;
    }
    if (t == List<_ichqjx4b.SimilarIssueHint>) {
      return (data as List)
              .map((e) => deserialize<_ichqjx4b.SimilarIssueHint>(e))
              .toList()
          as T;
    }
    if (t == List<_ixu0xthh.CampusIssue>) {
      return (data as List)
              .map((e) => deserialize<_ixu0xthh.CampusIssue>(e))
              .toList()
          as T;
    }
    if (t == List<_i9ykpppj.CampusDepartment>) {
      return (data as List)
              .map((e) => deserialize<_i9ykpppj.CampusDepartment>(e))
              .toList()
          as T;
    }
    if (t == List<_iwh0sfac.SlaPolicy>) {
      return (data as List)
              .map((e) => deserialize<_iwh0sfac.SlaPolicy>(e))
              .toList()
          as T;
    }
    if (t == List<_i4mk3fat.Idea>) {
      return (data as List).map((e) => deserialize<_i4mk3fat.Idea>(e)).toList()
          as T;
    }
    if (t == List<_iqzhvvzk.TenantPublicConfig>) {
      return (data as List)
              .map((e) => deserialize<_iqzhvvzk.TenantPublicConfig>(e))
              .toList()
          as T;
    }
    if (t == List<_ivmvwl31.Organization>) {
      return (data as List)
              .map((e) => deserialize<_ivmvwl31.Organization>(e))
              .toList()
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
      _i6meya0m.CampusUserMetadata => 'CampusUserMetadata',
      _iv2jdu52.RoleAuditLog => 'RoleAuditLog',
      _ieu9ne00.AdminIssuePage => 'AdminIssuePage',
      _iz6t4ir0.AdminIssueRow => 'AdminIssueRow',
      _i1egk63e.AttachmentUploadRequest => 'AttachmentUploadRequest',
      _iyfyhba5.CampusDepartment => 'CampusDepartment',
      _ieytros6.CampusIssue => 'CampusIssue',
      _it9qlzrh.CampusIssueDetail => 'CampusIssueDetail',
      _ie81ygiq.CampusIssueException => 'CampusIssueException',
      _i59h0kaq.CampusIssueStats => 'CampusIssueStats',
      _i8x8y3h6.CampusUserProfile => 'CampusUserProfile',
      _ip480o3z.ComplaintStatusHistory => 'ComplaintStatusHistory',
      _ihbexxxg.IssueAttachment => 'IssueAttachment',
      _iytazxe7.IssueUpvote => 'IssueUpvote',
      _irz2fk6x.SimilarIssueHint => 'SimilarIssueHint',
      _i3p0ebrz.SlaPolicy => 'SlaPolicy',
      _it64ixt2.Idea => 'Idea',
      _iu4huodx.CampusIssueEvent => 'CampusIssueEvent',
      _itao0csx.UserDeviceToken => 'UserDeviceToken',
      _iswl6sxc.UserNotificationPreference => 'UserNotificationPreference',
      _is19qswt.Organization => 'Organization',
      _igq9z9en.OrganizationMember => 'OrganizationMember',
      _i7xju4l4.TenantPublicConfig => 'TenantPublicConfig',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('campusfix.', '');
    }

    switch (data) {
      case _i6meya0m.CampusUserMetadata():
        return 'CampusUserMetadata';
      case _iv2jdu52.RoleAuditLog():
        return 'RoleAuditLog';
      case _ieu9ne00.AdminIssuePage():
        return 'AdminIssuePage';
      case _iz6t4ir0.AdminIssueRow():
        return 'AdminIssueRow';
      case _i1egk63e.AttachmentUploadRequest():
        return 'AttachmentUploadRequest';
      case _iyfyhba5.CampusDepartment():
        return 'CampusDepartment';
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
      case _ihbexxxg.IssueAttachment():
        return 'IssueAttachment';
      case _iytazxe7.IssueUpvote():
        return 'IssueUpvote';
      case _irz2fk6x.SimilarIssueHint():
        return 'SimilarIssueHint';
      case _i3p0ebrz.SlaPolicy():
        return 'SlaPolicy';
      case _it64ixt2.Idea():
        return 'Idea';
      case _iu4huodx.CampusIssueEvent():
        return 'CampusIssueEvent';
      case _itao0csx.UserDeviceToken():
        return 'UserDeviceToken';
      case _iswl6sxc.UserNotificationPreference():
        return 'UserNotificationPreference';
      case _is19qswt.Organization():
        return 'Organization';
      case _igq9z9en.OrganizationMember():
        return 'OrganizationMember';
      case _i7xju4l4.TenantPublicConfig():
        return 'TenantPublicConfig';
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
    if (dataClassName == 'CampusUserMetadata') {
      return deserialize<_i6meya0m.CampusUserMetadata>(data['data']);
    }
    if (dataClassName == 'RoleAuditLog') {
      return deserialize<_iv2jdu52.RoleAuditLog>(data['data']);
    }
    if (dataClassName == 'AdminIssuePage') {
      return deserialize<_ieu9ne00.AdminIssuePage>(data['data']);
    }
    if (dataClassName == 'AdminIssueRow') {
      return deserialize<_iz6t4ir0.AdminIssueRow>(data['data']);
    }
    if (dataClassName == 'AttachmentUploadRequest') {
      return deserialize<_i1egk63e.AttachmentUploadRequest>(data['data']);
    }
    if (dataClassName == 'CampusDepartment') {
      return deserialize<_iyfyhba5.CampusDepartment>(data['data']);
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
    if (dataClassName == 'IssueAttachment') {
      return deserialize<_ihbexxxg.IssueAttachment>(data['data']);
    }
    if (dataClassName == 'IssueUpvote') {
      return deserialize<_iytazxe7.IssueUpvote>(data['data']);
    }
    if (dataClassName == 'SimilarIssueHint') {
      return deserialize<_irz2fk6x.SimilarIssueHint>(data['data']);
    }
    if (dataClassName == 'SlaPolicy') {
      return deserialize<_i3p0ebrz.SlaPolicy>(data['data']);
    }
    if (dataClassName == 'Idea') {
      return deserialize<_it64ixt2.Idea>(data['data']);
    }
    if (dataClassName == 'CampusIssueEvent') {
      return deserialize<_iu4huodx.CampusIssueEvent>(data['data']);
    }
    if (dataClassName == 'UserDeviceToken') {
      return deserialize<_itao0csx.UserDeviceToken>(data['data']);
    }
    if (dataClassName == 'UserNotificationPreference') {
      return deserialize<_iswl6sxc.UserNotificationPreference>(data['data']);
    }
    if (dataClassName == 'Organization') {
      return deserialize<_is19qswt.Organization>(data['data']);
    }
    if (dataClassName == 'OrganizationMember') {
      return deserialize<_igq9z9en.OrganizationMember>(data['data']);
    }
    if (dataClassName == 'TenantPublicConfig') {
      return deserialize<_i7xju4l4.TenantPublicConfig>(data['data']);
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
    _iaic.Protocol().registerHostProtocol('campusfix', this);
    _iacc.Protocol().registerHostProtocol('campusfix', this);
  }

  @override
  String getModuleName() => 'campusfix';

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
