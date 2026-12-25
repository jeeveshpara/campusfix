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
import 'package:campusfix_server/src/generated/future_calls.dart' as _i4i7ts56;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../auth/user_profile_endpoint.dart' as _id86qcdr;
import '../campus_issues/attachment_endpoint.dart' as _il1ymra0;
import '../campus_issues/campus_issue_endpoint.dart' as _in79npos;
import '../ideas/idea_endpoint.dart' as _i4cjlrah;
import '../notifications/notification_endpoint.dart' as _ibyw8x7k;
import '../organizations/tenant_config_endpoint.dart' as _ipuasw2f;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'userProfile': _id86qcdr.UserProfileEndpoint()
        ..initialize(
          server,
          'userProfile',
          null,
        ),
      'attachment': _il1ymra0.AttachmentEndpoint()
        ..initialize(
          server,
          'attachment',
          null,
        ),
      'campusIssue': _in79npos.CampusIssueEndpoint()
        ..initialize(
          server,
          'campusIssue',
          null,
        ),
      'idea': _i4cjlrah.IdeaEndpoint()
        ..initialize(
          server,
          'idea',
          null,
        ),
      'notification': _ibyw8x7k.NotificationEndpoint()
        ..initialize(
          server,
          'notification',
          null,
        ),
      'tenantConfig': _ipuasw2f.TenantConfigEndpoint()
        ..initialize(
          server,
          'tenantConfig',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startCampusRegistration': _is.MethodConnector(
          name: 'startCampusRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'campusSlug': _is.ParameterDescription(
              name: 'campusSlug',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startCampusRegistration(
                    session,
                    email: params['email'],
                    campusSlug: params['campusSlug'],
                  ),
        ),
        'startCollegeOnboarding': _is.MethodConnector(
          name: 'startCollegeOnboarding',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'collegeName': _is.ParameterDescription(
              name: 'collegeName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startCollegeOnboarding(
                    session,
                    email: params['email'],
                    collegeName: params['collegeName'],
                    slug: params['slug'],
                  ),
        ),
        'finishCollegeRegistration': _is.MethodConnector(
          name: 'finishCollegeRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fullName': _is.ParameterDescription(
              name: 'fullName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'collegeName': _is.ParameterDescription(
              name: 'collegeName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'allowedEmailDomains': _is.ParameterDescription(
              name: 'allowedEmailDomains',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'requireDomainMatch': _is.ParameterDescription(
              name: 'requireDomainMatch',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'buildings': _is.ParameterDescription(
              name: 'buildings',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishCollegeRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                    fullName: params['fullName'],
                    collegeName: params['collegeName'],
                    slug: params['slug'],
                    allowedEmailDomains: params['allowedEmailDomains'],
                    requireDomainMatch: params['requireDomainMatch'],
                    buildings: params['buildings'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['userProfile'] = _is.EndpointConnector(
      name: 'userProfile',
      endpoint: endpoints['userProfile']!,
      methodConnectors: {
        'me': _is.MethodConnector(
          name: 'me',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .me(session),
        ),
        'verifyRole': _is.MethodConnector(
          name: 'verifyRole',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .verifyRole(session),
        ),
        'updateFullName': _is.MethodConnector(
          name: 'updateFullName',
          params: {
            'fullName': _is.ParameterDescription(
              name: 'fullName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .updateFullName(
                        session,
                        params['fullName'],
                      ),
        ),
        'listAdmins': _is.MethodConnector(
          name: 'listAdmins',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .listAdmins(session),
        ),
        'listAssignableStaff': _is.MethodConnector(
          name: 'listAssignableStaff',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .listAssignableStaff(session),
        ),
        'listUsers': _is.MethodConnector(
          name: 'listUsers',
          params: {
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .listUsers(
                        session,
                        role: params['role'],
                        query: params['query'],
                      ),
        ),
        'setUserRole': _is.MethodConnector(
          name: 'setUserRole',
          params: {
            'targetAuthUserId': _is.ParameterDescription(
              name: 'targetAuthUserId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'role': _is.ParameterDescription(
              name: 'role',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .setUserRole(
                        session,
                        params['targetAuthUserId'],
                        params['role'],
                        reason: params['reason'],
                      ),
        ),
        'setUserBlocked': _is.MethodConnector(
          name: 'setUserBlocked',
          params: {
            'targetAuthUserId': _is.ParameterDescription(
              name: 'targetAuthUserId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'blocked': _is.ParameterDescription(
              name: 'blocked',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .setUserBlocked(
                        session,
                        params['targetAuthUserId'],
                        params['blocked'],
                        reason: params['reason'],
                      ),
        ),
        'setUserDepartment': _is.MethodConnector(
          name: 'setUserDepartment',
          params: {
            'targetAuthUserId': _is.ParameterDescription(
              name: 'targetAuthUserId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'departmentId': _is.ParameterDescription(
              name: 'departmentId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .setUserDepartment(
                        session,
                        params['targetAuthUserId'],
                        params['departmentId'],
                      ),
        ),
        'listRoleAuditLogs': _is.MethodConnector(
          name: 'listRoleAuditLogs',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['userProfile'] as _id86qcdr.UserProfileEndpoint)
                      .listRoleAuditLogs(
                        session,
                        limit: params['limit'],
                        offset: params['offset'],
                      ),
        ),
      },
    );
    connectors['attachment'] = _is.EndpointConnector(
      name: 'attachment',
      endpoint: endpoints['attachment']!,
      methodConnectors: {
        'requestUploadUrl': _is.MethodConnector(
          name: 'requestUploadUrl',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'mimeType': _is.ParameterDescription(
              name: 'mimeType',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'sizeBytes': _is.ParameterDescription(
              name: 'sizeBytes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attachment'] as _il1ymra0.AttachmentEndpoint)
                      .requestUploadUrl(
                        session,
                        params['issueId'],
                        params['fileName'],
                        params['mimeType'],
                        params['sizeBytes'],
                        params['kind'],
                      ),
        ),
        'confirmUpload': _is.MethodConnector(
          name: 'confirmUpload',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'storagePath': _is.ParameterDescription(
              name: 'storagePath',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'fileName': _is.ParameterDescription(
              name: 'fileName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'mimeType': _is.ParameterDescription(
              name: 'mimeType',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'sizeBytes': _is.ParameterDescription(
              name: 'sizeBytes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attachment'] as _il1ymra0.AttachmentEndpoint)
                      .confirmUpload(
                        session,
                        params['issueId'],
                        params['storagePath'],
                        params['fileName'],
                        params['mimeType'],
                        params['sizeBytes'],
                        params['kind'],
                      ),
        ),
        'listForIssue': _is.MethodConnector(
          name: 'listForIssue',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attachment'] as _il1ymra0.AttachmentEndpoint)
                      .listForIssue(
                        session,
                        params['issueId'],
                      ),
        ),
        'getDownloadUrl': _is.MethodConnector(
          name: 'getDownloadUrl',
          params: {
            'attachmentId': _is.ParameterDescription(
              name: 'attachmentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attachment'] as _il1ymra0.AttachmentEndpoint)
                      .getDownloadUrl(
                        session,
                        params['attachmentId'],
                      ),
        ),
        'deleteAttachment': _is.MethodConnector(
          name: 'deleteAttachment',
          params: {
            'attachmentId': _is.ParameterDescription(
              name: 'attachmentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['attachment'] as _il1ymra0.AttachmentEndpoint)
                      .deleteAttachment(
                        session,
                        params['attachmentId'],
                      ),
        ),
      },
    );
    connectors['campusIssue'] = _is.EndpointConnector(
      name: 'campusIssue',
      endpoint: endpoints['campusIssue']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'location': _is.ParameterDescription(
              name: 'location',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'priority': _is.ParameterDescription(
              name: 'priority',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .create(
                        session,
                        params['title'],
                        params['description'],
                        params['category'],
                        params['location'],
                        priority: params['priority'],
                      ),
        ),
        'findSimilarIssues': _is.MethodConnector(
          name: 'findSimilarIssues',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'location': _is.ParameterDescription(
              name: 'location',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .findSimilarIssues(
                        session,
                        params['title'],
                        params['location'],
                      ),
        ),
        'toggleUpvote': _is.MethodConnector(
          name: 'toggleUpvote',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .toggleUpvote(
                        session,
                        params['issueId'],
                      ),
        ),
        'submitSatisfactionRating': _is.MethodConnector(
          name: 'submitSatisfactionRating',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'rating': _is.ParameterDescription(
              name: 'rating',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'comment': _is.ParameterDescription(
              name: 'comment',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .submitSatisfactionRating(
                        session,
                        params['issueId'],
                        params['rating'],
                        comment: params['comment'],
                      ),
        ),
        'reopenIssue': _is.MethodConnector(
          name: 'reopenIssue',
          params: {
            'issueId': _is.ParameterDescription(
              name: 'issueId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .reopenIssue(
                        session,
                        params['issueId'],
                        params['reason'],
                      ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .list(session),
        ),
        'listMyIssues': _is.MethodConnector(
          name: 'listMyIssues',
          params: {
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'location': _is.ParameterDescription(
              name: 'location',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .listMyIssues(
                        session,
                        status: params['status'],
                        category: params['category'],
                        location: params['location'],
                        query: params['query'],
                      ),
        ),
        'listAll': _is.MethodConnector(
          name: 'listAll',
          params: {
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'location': _is.ParameterDescription(
              name: 'location',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .listAll(
                        session,
                        status: params['status'],
                        category: params['category'],
                        location: params['location'],
                        query: params['query'],
                        limit: params['limit'],
                        offset: params['offset'],
                      ),
        ),
        'listAllDetailed': _is.MethodConnector(
          name: 'listAllDetailed',
          params: {
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'location': _is.ParameterDescription(
              name: 'location',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'priority': _is.ParameterDescription(
              name: 'priority',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'departmentId': _is.ParameterDescription(
              name: 'departmentId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'onlyUnassigned': _is.ParameterDescription(
              name: 'onlyUnassigned',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'onlyAssigned': _is.ParameterDescription(
              name: 'onlyAssigned',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'openOnly': _is.ParameterDescription(
              name: 'openOnly',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'onlySlaBreached': _is.ParameterDescription(
              name: 'onlySlaBreached',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'assignedAdminId': _is.ParameterDescription(
              name: 'assignedAdminId',
              type: _is.getType<_is.UuidValue?>(),
              nullable: true,
            ),
            'startDate': _is.ParameterDescription(
              name: 'startDate',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
            'endDate': _is.ParameterDescription(
              name: 'endDate',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
            'sortBy': _is.ParameterDescription(
              name: 'sortBy',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .listAllDetailed(
                        session,
                        status: params['status'],
                        category: params['category'],
                        location: params['location'],
                        query: params['query'],
                        priority: params['priority'],
                        departmentId: params['departmentId'],
                        onlyUnassigned: params['onlyUnassigned'],
                        onlyAssigned: params['onlyAssigned'],
                        openOnly: params['openOnly'],
                        onlySlaBreached: params['onlySlaBreached'],
                        assignedAdminId: params['assignedAdminId'],
                        startDate: params['startDate'],
                        endDate: params['endDate'],
                        sortBy: params['sortBy'],
                        limit: params['limit'],
                        offset: params['offset'],
                      ),
        ),
        'getDetail': _is.MethodConnector(
          name: 'getDetail',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .getDetail(
                        session,
                        params['id'],
                      ),
        ),
        'assign': _is.MethodConnector(
          name: 'assign',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'adminId': _is.ParameterDescription(
              name: 'adminId',
              type: _is.getType<_is.UuidValue?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .assign(
                        session,
                        params['id'],
                        params['adminId'],
                      ),
        ),
        'reassignDepartment': _is.MethodConnector(
          name: 'reassignDepartment',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'departmentId': _is.ParameterDescription(
              name: 'departmentId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'remarks': _is.ParameterDescription(
              name: 'remarks',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .reassignDepartment(
                        session,
                        params['id'],
                        params['departmentId'],
                        remarks: params['remarks'],
                      ),
        ),
        'updateStatus': _is.MethodConnector(
          name: 'updateStatus',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'newStatus': _is.ParameterDescription(
              name: 'newStatus',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'remarks': _is.ParameterDescription(
              name: 'remarks',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .updateStatus(
                        session,
                        params['id'],
                        params['newStatus'],
                        remarks: params['remarks'],
                      ),
        ),
        'addRemark': _is.MethodConnector(
          name: 'addRemark',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'remark': _is.ParameterDescription(
              name: 'remark',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .addRemark(
                        session,
                        params['id'],
                        params['remark'],
                      ),
        ),
        'listDepartments': _is.MethodConnector(
          name: 'listDepartments',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .listDepartments(session),
        ),
        'listSlaPolicies': _is.MethodConnector(
          name: 'listSlaPolicies',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .listSlaPolicies(session),
        ),
        'upsertSlaPolicy': _is.MethodConnector(
          name: 'upsertSlaPolicy',
          params: {
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'priority': _is.ParameterDescription(
              name: 'priority',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'firstResponseMinutes': _is.ParameterDescription(
              name: 'firstResponseMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'resolutionMinutes': _is.ParameterDescription(
              name: 'resolutionMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'escalateUnassignedMinutes': _is.ParameterDescription(
              name: 'escalateUnassignedMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .upsertSlaPolicy(
                        session,
                        category: params['category'],
                        priority: params['priority'],
                        firstResponseMinutes: params['firstResponseMinutes'],
                        resolutionMinutes: params['resolutionMinutes'],
                        escalateUnassignedMinutes:
                            params['escalateUnassignedMinutes'],
                      ),
        ),
        'runSlaScanNow': _is.MethodConnector(
          name: 'runSlaScanNow',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .runSlaScanNow(session),
        ),
        'softDelete': _is.MethodConnector(
          name: 'softDelete',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .softDelete(
                        session,
                        params['id'],
                        reason: params['reason'],
                      ),
        ),
        'getStats': _is.MethodConnector(
          name: 'getStats',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['campusIssue'] as _in79npos.CampusIssueEndpoint)
                      .getStats(session),
        ),
      },
    );
    connectors['idea'] = _is.EndpointConnector(
      name: 'idea',
      endpoint: endpoints['idea']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).create(
                session,
                params['title'],
                params['category'],
              ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).list(session),
        ),
        'random': _is.MethodConnector(
          name: 'random',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).random(session),
        ),
      },
    );
    connectors['notification'] = _is.EndpointConnector(
      name: 'notification',
      endpoint: endpoints['notification']!,
      methodConnectors: {
        'getPreferences': _is.MethodConnector(
          name: 'getPreferences',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .getPreferences(session),
        ),
        'updatePreferences': _is.MethodConnector(
          name: 'updatePreferences',
          params: {
            'emailEnabled': _is.ParameterDescription(
              name: 'emailEnabled',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'pushEnabled': _is.ParameterDescription(
              name: 'pushEnabled',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'realtimeEnabled': _is.ParameterDescription(
              name: 'realtimeEnabled',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .updatePreferences(
                        session,
                        emailEnabled: params['emailEnabled'],
                        pushEnabled: params['pushEnabled'],
                        realtimeEnabled: params['realtimeEnabled'],
                      ),
        ),
        'registerDeviceToken': _is.MethodConnector(
          name: 'registerDeviceToken',
          params: {
            'fcmToken': _is.ParameterDescription(
              name: 'fcmToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'platform': _is.ParameterDescription(
              name: 'platform',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'deviceLabel': _is.ParameterDescription(
              name: 'deviceLabel',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .registerDeviceToken(
                        session,
                        params['fcmToken'],
                        params['platform'],
                        deviceLabel: params['deviceLabel'],
                      ),
        ),
        'unregisterDeviceToken': _is.MethodConnector(
          name: 'unregisterDeviceToken',
          params: {
            'fcmToken': _is.ParameterDescription(
              name: 'fcmToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .unregisterDeviceToken(
                        session,
                        params['fcmToken'],
                      ),
        ),
        'watchUpdates': _is.MethodStreamConnector(
          name: 'watchUpdates',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                  .watchUpdates(session),
        ),
      },
    );
    connectors['tenantConfig'] = _is.EndpointConnector(
      name: 'tenantConfig',
      endpoint: endpoints['tenantConfig']!,
      methodConnectors: {
        'resolveCampus': _is.MethodConnector(
          name: 'resolveCampus',
          params: {
            'host': _is.ParameterDescription(
              name: 'host',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .resolveCampus(
                        session,
                        host: params['host'],
                        slug: params['slug'],
                      ),
        ),
        'listActiveCampuses': _is.MethodConnector(
          name: 'listActiveCampuses',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .listActiveCampuses(session),
        ),
        'listAllOrganizations': _is.MethodConnector(
          name: 'listAllOrganizations',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .listAllOrganizations(session),
        ),
        'getMyOrganization': _is.MethodConnector(
          name: 'getMyOrganization',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .getMyOrganization(session),
        ),
        'createOrganization': _is.MethodConnector(
          name: 'createOrganization',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'slug': _is.ParameterDescription(
              name: 'slug',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'allowedEmailDomains': _is.ParameterDescription(
              name: 'allowedEmailDomains',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'requireDomainMatch': _is.ParameterDescription(
              name: 'requireDomainMatch',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'autoVerifyAllowedDomains': _is.ParameterDescription(
              name: 'autoVerifyAllowedDomains',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'categories': _is.ParameterDescription(
              name: 'categories',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'buildings': _is.ParameterDescription(
              name: 'buildings',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'adminEmails': _is.ParameterDescription(
              name: 'adminEmails',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'primaryColorHex': _is.ParameterDescription(
              name: 'primaryColorHex',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .createOrganization(
                        session,
                        name: params['name'],
                        slug: params['slug'],
                        allowedEmailDomains: params['allowedEmailDomains'],
                        requireDomainMatch: params['requireDomainMatch'],
                        autoVerifyAllowedDomains:
                            params['autoVerifyAllowedDomains'],
                        categories: params['categories'],
                        buildings: params['buildings'],
                        adminEmails: params['adminEmails'],
                        primaryColorHex: params['primaryColorHex'],
                      ),
        ),
        'updateMyOrganization': _is.MethodConnector(
          name: 'updateMyOrganization',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'allowedEmailDomains': _is.ParameterDescription(
              name: 'allowedEmailDomains',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'requireDomainMatch': _is.ParameterDescription(
              name: 'requireDomainMatch',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'autoVerifyAllowedDomains': _is.ParameterDescription(
              name: 'autoVerifyAllowedDomains',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'categories': _is.ParameterDescription(
              name: 'categories',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'buildings': _is.ParameterDescription(
              name: 'buildings',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'adminEmails': _is.ParameterDescription(
              name: 'adminEmails',
              type: _is.getType<List<String>?>(),
              nullable: true,
            ),
            'primaryColorHex': _is.ParameterDescription(
              name: 'primaryColorHex',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'isActive': _is.ParameterDescription(
              name: 'isActive',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['tenantConfig'] as _ipuasw2f.TenantConfigEndpoint)
                      .updateMyOrganization(
                        session,
                        name: params['name'],
                        allowedEmailDomains: params['allowedEmailDomains'],
                        requireDomainMatch: params['requireDomainMatch'],
                        autoVerifyAllowedDomains:
                            params['autoVerifyAllowedDomains'],
                        categories: params['categories'],
                        buildings: params['buildings'],
                        adminEmails: params['adminEmails'],
                        primaryColorHex: params['primaryColorHex'],
                        isActive: params['isActive'],
                      ),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _i4i7ts56.FutureCalls();
  }
}
