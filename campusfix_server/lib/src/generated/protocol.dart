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
import 'package:campusfix_server/src/generated/auth/role_audit_log.dart'
    as _i5xlhqmo;
import 'package:campusfix_server/src/generated/campus_issues/campus_department.dart'
    as _ioa47w5d;
import 'package:campusfix_server/src/generated/campus_issues/campus_issue.dart'
    as _iwqchfxc;
import 'package:campusfix_server/src/generated/campus_issues/campus_user_profile.dart'
    as _iny0v6zh;
import 'package:campusfix_server/src/generated/campus_issues/issue_attachment.dart'
    as _idqg2ekc;
import 'package:campusfix_server/src/generated/campus_issues/similar_issue_hint.dart'
    as _itlvdlxs;
import 'package:campusfix_server/src/generated/campus_issues/sla_policy.dart'
    as _ijhqiosl;
import 'package:campusfix_server/src/generated/ideas/idea.dart' as _ijj4vwpx;
import 'package:campusfix_server/src/generated/organizations/organization.dart'
    as _i6pf79i7;
import 'package:campusfix_server/src/generated/organizations/tenant_public_config.dart'
    as _idmpbknu;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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
          _is.getType<_i6meya0m.CampusUserMetadata>,
          _is.getType<_iv2jdu52.RoleAuditLog>,
          _is.getType<_ieu9ne00.AdminIssuePage>,
          _is.getType<_iz6t4ir0.AdminIssueRow>,
          _is.getType<_i1egk63e.AttachmentUploadRequest>,
          _is.getType<_iyfyhba5.CampusDepartment>,
          _is.getType<_ieytros6.CampusIssue>,
          _is.getType<_it9qlzrh.CampusIssueDetail>,
          _is.getType<_ie81ygiq.CampusIssueException>,
          _is.getType<_i59h0kaq.CampusIssueStats>,
          _is.getType<_i8x8y3h6.CampusUserProfile>,
          _is.getType<_ip480o3z.ComplaintStatusHistory>,
          _is.getType<_ihbexxxg.IssueAttachment>,
          _is.getType<_iytazxe7.IssueUpvote>,
          _is.getType<_irz2fk6x.SimilarIssueHint>,
          _is.getType<_i3p0ebrz.SlaPolicy>,
          _is.getType<_it64ixt2.Idea>,
          _is.getType<_iu4huodx.CampusIssueEvent>,
          _is.getType<_itao0csx.UserDeviceToken>,
          _is.getType<_iswl6sxc.UserNotificationPreference>,
          _is.getType<_is19qswt.Organization>,
          _is.getType<_igq9z9en.OrganizationMember>,
          _is.getType<_i7xju4l4.TenantPublicConfig>,
          _is.getType<_i6meya0m.CampusUserMetadata?>,
          _is.getType<_iv2jdu52.RoleAuditLog?>,
          _is.getType<_ieu9ne00.AdminIssuePage?>,
          _is.getType<_iz6t4ir0.AdminIssueRow?>,
          _is.getType<_i1egk63e.AttachmentUploadRequest?>,
          _is.getType<_iyfyhba5.CampusDepartment?>,
          _is.getType<_ieytros6.CampusIssue?>,
          _is.getType<_it9qlzrh.CampusIssueDetail?>,
          _is.getType<_ie81ygiq.CampusIssueException?>,
          _is.getType<_i59h0kaq.CampusIssueStats?>,
          _is.getType<_i8x8y3h6.CampusUserProfile?>,
          _is.getType<_ip480o3z.ComplaintStatusHistory?>,
          _is.getType<_ihbexxxg.IssueAttachment?>,
          _is.getType<_iytazxe7.IssueUpvote?>,
          _is.getType<_irz2fk6x.SimilarIssueHint?>,
          _is.getType<_i3p0ebrz.SlaPolicy?>,
          _is.getType<_it64ixt2.Idea?>,
          _is.getType<_iu4huodx.CampusIssueEvent?>,
          _is.getType<_itao0csx.UserDeviceToken?>,
          _is.getType<_iswl6sxc.UserNotificationPreference?>,
          _is.getType<_is19qswt.Organization?>,
          _is.getType<_igq9z9en.OrganizationMember?>,
          _is.getType<_i7xju4l4.TenantPublicConfig?>,
          _is.getType<List<_iz6t4ir0.AdminIssueRow>>,
          _is.getType<List<_ip480o3z.ComplaintStatusHistory>>,
          _is.getType<List<_ihbexxxg.IssueAttachment>>,
          _is.getType<List<_ihbexxxg.IssueAttachment>?>,
          _is.getType<Map<String, int>>,
          _is.getType<Map<String, int>?>,
          _is.getType<List<String>>,
          _is.getType<List<String>>,
          _is.getType<List<String>?>,
          _is.getType<List<_iny0v6zh.CampusUserProfile>>,
          _is.getType<List<_i5xlhqmo.RoleAuditLog>>,
          _is.getType<List<_idqg2ekc.IssueAttachment>>,
          _is.getType<List<_itlvdlxs.SimilarIssueHint>>,
          _is.getType<List<_iwqchfxc.CampusIssue>>,
          _is.getType<List<_ioa47w5d.CampusDepartment>>,
          _is.getType<List<_ijhqiosl.SlaPolicy>>,
          _is.getType<List<_ijj4vwpx.Idea>>,
          _is.getType<List<_idmpbknu.TenantPublicConfig>>,
          _is.getType<List<_i6pf79i7.Organization>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'campus_department',
      dartName: 'CampusDepartment',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'defaultCategories',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_department_fk_0',
          columns: ['organizationId'],
          referenceTable: 'organization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'campus_department_org_code_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'campus_issue',
      dartName: 'CampusIssue',
      schema: 'public',
      module: 'campusfix',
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
        _isp.ColumnDefinition(
          name: 'priority',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'departmentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'firstResponseAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'responseDueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'resolutionDueAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'slaBreached',
          columnType: _isp.ColumnType.boolean,
          isNullable: true,
          dartType: 'bool?',
        ),
        _isp.ColumnDefinition(
          name: 'escalatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'upvoteCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'satisfactionRating',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'feedbackComment',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'ratedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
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
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_issue_fk_3',
          columns: ['departmentId'],
          referenceTable: 'campus_department',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_issue_fk_4',
          columns: ['organizationId'],
          referenceTable: 'organization',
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
        _isp.IndexDefinition(
          indexName: 'campus_issue_priority_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'priority',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_department_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'departmentId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_sla_breached_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'slaBreached',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_issue_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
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
      name: 'campus_user_metadata',
      dartName: 'CampusUserMetadata',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'departmentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_user_metadata_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'campus_user_metadata_fk_1',
          columns: ['departmentId'],
          referenceTable: 'campus_department',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'campus_user_metadata_auth_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'campus_user_metadata_dept_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'departmentId',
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
      module: 'campusfix',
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
      module: 'campusfix',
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
    _isp.TableDefinition(
      name: 'issue_attachment',
      dartName: 'IssueAttachment',
      schema: 'public',
      module: 'campusfix',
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
          name: 'uploaderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'uploaderName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'storageId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'storagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fileName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mimeType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sizeBytes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'issue_attachment_fk_0',
          columns: ['issueId'],
          referenceTable: 'campus_issue',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'issue_attachment_fk_1',
          columns: ['uploaderId'],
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
          indexName: 'issue_attachment_issue_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'issueId',
            ),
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
          indexName: 'issue_attachment_storage_path_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'storageId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'storagePath',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'issue_upvote',
      dartName: 'IssueUpvote',
      schema: 'public',
      module: 'campusfix',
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
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'issue_upvote_fk_0',
          columns: ['issueId'],
          referenceTable: 'campus_issue',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'issue_upvote_fk_1',
          columns: ['userId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'issue_upvote_issue_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'issueId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'issue_upvote_issue_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'issueId',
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
      name: 'organization',
      dartName: 'Organization',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'slug',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'allowedEmailDomains',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'requireDomainMatch',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'autoVerifyAllowedDomains',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'categoriesJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'buildingsJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'adminEmailsJson',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'primaryColorHex',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'organization_slug_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'slug',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'organization_member',
      dartName: 'OrganizationMember',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'departmentId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'organization_member_fk_0',
          columns: ['organizationId'],
          referenceTable: 'organization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'organization_member_fk_1',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'organization_member_fk_2',
          columns: ['departmentId'],
          referenceTable: 'campus_department',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'org_member_org_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'org_member_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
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
      name: 'role_audit_log',
      dartName: 'RoleAuditLog',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'actorUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'actorDisplayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'targetUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'targetDisplayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'action',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'previousValue',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'newValue',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'role_audit_log_fk_0',
          columns: ['organizationId'],
          referenceTable: 'organization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'role_audit_log_fk_1',
          columns: ['actorUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'role_audit_log_fk_2',
          columns: ['targetUserId'],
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
          indexName: 'role_audit_log_created_idx',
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
          indexName: 'role_audit_log_target_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'targetUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'role_audit_log_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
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
      name: 'sla_policy',
      dartName: 'SlaPolicy',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'priority',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'firstResponseMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'resolutionMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'escalateUnassignedMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'sla_policy_fk_0',
          columns: ['organizationId'],
          referenceTable: 'organization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sla_policy_org_cat_prio_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'category',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'priority',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'user_device_token',
      dartName: 'UserDeviceToken',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'fcmToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'platform',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'deviceLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'user_device_token_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'user_device_token_fcm_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'fcmToken',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'user_device_token_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'isActive',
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
      name: 'user_notification_preference',
      dartName: 'UserNotificationPreference',
      schema: 'public',
      module: 'campusfix',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'emailEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'pushEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'realtimeEnabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'user_notification_preference_fk_0',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'user_notif_pref_auth_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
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
    if (t == _is.getType<_i6meya0m.CampusUserMetadata?>()) {
      return (data != null ? _i6meya0m.CampusUserMetadata.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iv2jdu52.RoleAuditLog?>()) {
      return (data != null ? _iv2jdu52.RoleAuditLog.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ieu9ne00.AdminIssuePage?>()) {
      return (data != null ? _ieu9ne00.AdminIssuePage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz6t4ir0.AdminIssueRow?>()) {
      return (data != null ? _iz6t4ir0.AdminIssueRow.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i1egk63e.AttachmentUploadRequest?>()) {
      return (data != null
              ? _i1egk63e.AttachmentUploadRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iyfyhba5.CampusDepartment?>()) {
      return (data != null ? _iyfyhba5.CampusDepartment.fromJson(data) : null)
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
    if (t == _is.getType<_ihbexxxg.IssueAttachment?>()) {
      return (data != null ? _ihbexxxg.IssueAttachment.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iytazxe7.IssueUpvote?>()) {
      return (data != null ? _iytazxe7.IssueUpvote.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irz2fk6x.SimilarIssueHint?>()) {
      return (data != null ? _irz2fk6x.SimilarIssueHint.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i3p0ebrz.SlaPolicy?>()) {
      return (data != null ? _i3p0ebrz.SlaPolicy.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iu4huodx.CampusIssueEvent?>()) {
      return (data != null ? _iu4huodx.CampusIssueEvent.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_itao0csx.UserDeviceToken?>()) {
      return (data != null ? _itao0csx.UserDeviceToken.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iswl6sxc.UserNotificationPreference?>()) {
      return (data != null
              ? _iswl6sxc.UserNotificationPreference.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_is19qswt.Organization?>()) {
      return (data != null ? _is19qswt.Organization.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igq9z9en.OrganizationMember?>()) {
      return (data != null ? _igq9z9en.OrganizationMember.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7xju4l4.TenantPublicConfig?>()) {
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
    if (t == _is.getType<List<_ihbexxxg.IssueAttachment>?>()) {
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
    if (t == _is.getType<Map<String, int>?>()) {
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
    if (t == _is.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_iny0v6zh.CampusUserProfile>) {
      return (data as List)
              .map((e) => deserialize<_iny0v6zh.CampusUserProfile>(e))
              .toList()
          as T;
    }
    if (t == List<_i5xlhqmo.RoleAuditLog>) {
      return (data as List)
              .map((e) => deserialize<_i5xlhqmo.RoleAuditLog>(e))
              .toList()
          as T;
    }
    if (t == List<_idqg2ekc.IssueAttachment>) {
      return (data as List)
              .map((e) => deserialize<_idqg2ekc.IssueAttachment>(e))
              .toList()
          as T;
    }
    if (t == List<_itlvdlxs.SimilarIssueHint>) {
      return (data as List)
              .map((e) => deserialize<_itlvdlxs.SimilarIssueHint>(e))
              .toList()
          as T;
    }
    if (t == List<_iwqchfxc.CampusIssue>) {
      return (data as List)
              .map((e) => deserialize<_iwqchfxc.CampusIssue>(e))
              .toList()
          as T;
    }
    if (t == List<_ioa47w5d.CampusDepartment>) {
      return (data as List)
              .map((e) => deserialize<_ioa47w5d.CampusDepartment>(e))
              .toList()
          as T;
    }
    if (t == List<_ijhqiosl.SlaPolicy>) {
      return (data as List)
              .map((e) => deserialize<_ijhqiosl.SlaPolicy>(e))
              .toList()
          as T;
    }
    if (t == List<_ijj4vwpx.Idea>) {
      return (data as List).map((e) => deserialize<_ijj4vwpx.Idea>(e)).toList()
          as T;
    }
    if (t == List<_idmpbknu.TenantPublicConfig>) {
      return (data as List)
              .map((e) => deserialize<_idmpbknu.TenantPublicConfig>(e))
              .toList()
          as T;
    }
    if (t == List<_i6pf79i7.Organization>) {
      return (data as List)
              .map((e) => deserialize<_i6pf79i7.Organization>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    _iais.Protocol().registerHostProtocol('campusfix', this);
    _iacs.Protocol().registerHostProtocol('campusfix', this);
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
      case _i6meya0m.CampusUserMetadata:
        return _i6meya0m.CampusUserMetadata.t;
      case _iv2jdu52.RoleAuditLog:
        return _iv2jdu52.RoleAuditLog.t;
      case _iyfyhba5.CampusDepartment:
        return _iyfyhba5.CampusDepartment.t;
      case _ieytros6.CampusIssue:
        return _ieytros6.CampusIssue.t;
      case _ip480o3z.ComplaintStatusHistory:
        return _ip480o3z.ComplaintStatusHistory.t;
      case _ihbexxxg.IssueAttachment:
        return _ihbexxxg.IssueAttachment.t;
      case _iytazxe7.IssueUpvote:
        return _iytazxe7.IssueUpvote.t;
      case _i3p0ebrz.SlaPolicy:
        return _i3p0ebrz.SlaPolicy.t;
      case _it64ixt2.Idea:
        return _it64ixt2.Idea.t;
      case _itao0csx.UserDeviceToken:
        return _itao0csx.UserDeviceToken.t;
      case _iswl6sxc.UserNotificationPreference:
        return _iswl6sxc.UserNotificationPreference.t;
      case _is19qswt.Organization:
        return _is19qswt.Organization.t;
      case _igq9z9en.OrganizationMember:
        return _igq9z9en.OrganizationMember.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
