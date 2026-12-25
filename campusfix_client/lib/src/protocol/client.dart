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
import 'dart:async' as _ida;
import 'package:campusfix_client/src/protocol/auth/role_audit_log.dart'
    as _ij48c5ym;
import 'package:campusfix_client/src/protocol/campus_issues/admin_issue_page.dart'
    as _i51xq7n1;
import 'package:campusfix_client/src/protocol/campus_issues/attachment_upload_request.dart'
    as _i8fgpzb9;
import 'package:campusfix_client/src/protocol/campus_issues/campus_department.dart'
    as _i9ykpppj;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue.dart'
    as _ixu0xthh;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue_detail.dart'
    as _ifknkv1q;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue_stats.dart'
    as _i0zywc9x;
import 'package:campusfix_client/src/protocol/campus_issues/campus_user_profile.dart'
    as _i8xexyi8;
import 'package:campusfix_client/src/protocol/campus_issues/issue_attachment.dart'
    as _izsj65mf;
import 'package:campusfix_client/src/protocol/campus_issues/similar_issue_hint.dart'
    as _ichqjx4b;
import 'package:campusfix_client/src/protocol/campus_issues/sla_policy.dart'
    as _iwh0sfac;
import 'package:campusfix_client/src/protocol/ideas/idea.dart' as _i4mk3fat;
import 'package:campusfix_client/src/protocol/notifications/campus_issue_event.dart'
    as _iac3ddvp;
import 'package:campusfix_client/src/protocol/notifications/user_device_token.dart'
    as _iqrkxvxh;
import 'package:campusfix_client/src/protocol/notifications/user_notification_preference.dart'
    as _in4n0rfj;
import 'package:campusfix_client/src/protocol/organizations/organization.dart'
    as _ivmvwl31;
import 'package:campusfix_client/src/protocol/organizations/tenant_public_config.dart'
    as _iqzhvvzk;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Email/password identity provider endpoint for CampusFix with multi-tenant
/// campus domain enforcement, verified college self-onboarding, and per-campus
/// admin allowlist promotion.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts registration scoped to a target campus ([campusSlug]), enforcing
  /// `Organization.requireDomainMatch` & `allowedEmailDomains` server-side.
  _ida.Future<_isc.UuidValue> startCampusRegistration({
    required String email,
    String? campusSlug,
  }) => caller.callServerEndpoint<_isc.UuidValue>(
    'emailIdp',
    'startCampusRegistration',
    {
      'email': email,
      'campusSlug': campusSlug,
    },
  );

  /// Validates new college metadata and starts email OTP verification for the
  /// registering college administrator (`/college/register`).
  _ida.Future<_isc.UuidValue> startCollegeOnboarding({
    required String email,
    required String collegeName,
    required String slug,
  }) => caller.callServerEndpoint<_isc.UuidValue>(
    'emailIdp',
    'startCollegeOnboarding',
    {
      'email': email,
      'collegeName': collegeName,
      'slug': slug,
    },
  );

  /// Completes verified email onboarding for a new college, creates the
  /// [Organization], seeds its departments & SLA policies, promotes the verified
  /// creator to `ADMIN` of that college only, and signs them in.
  _ida.Future<_iacc.AuthSuccess> finishCollegeRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
    required String collegeName,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    List<String>? buildings,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishCollegeRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
      'fullName': fullName,
      'collegeName': collegeName,
      'slug': slug,
      'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'buildings': buildings,
    },
  );

  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// Endpoint for rotating and refreshing JWT access tokens.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Authenticated profile and server-authoritative role management endpoint.
/// {@category Endpoint}
class EndpointUserProfile extends _isc.EndpointRef {
  EndpointUserProfile(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userProfile';

  /// Returns the caller's profile and authoritative role, enforcing `!blocked`.
  _ida.Future<_i8xexyi8.CampusUserProfile> me() =>
      caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
        'userProfile',
        'me',
        {},
      );

  /// Returns the server-authoritative DB role (`STUDENT`, `TECHNICIAN`,
  /// `ADMIN`, or `SUPER_ADMIN`).
  _ida.Future<String> verifyRole() => caller.callServerEndpoint<String>(
    'userProfile',
    'verifyRole',
    {},
  );

  /// Updates the caller's own full name in `serverpod_auth_core`.
  _ida.Future<_i8xexyi8.CampusUserProfile> updateFullName(String fullName) =>
      caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
        'userProfile',
        'updateFullName',
        {'fullName': fullName},
      );

  /// Lists all users holding `ADMIN` or `SUPER_ADMIN` roles (admin-only).
  _ida.Future<List<_i8xexyi8.CampusUserProfile>> listAdmins() =>
      caller.callServerEndpoint<List<_i8xexyi8.CampusUserProfile>>(
        'userProfile',
        'listAdmins',
        {},
      );

  /// Lists all operations staff eligible for complaint assignment
  /// (`SUPER_ADMIN`, `ADMIN`, and `TECHNICIAN`).
  _ida.Future<List<_i8xexyi8.CampusUserProfile>> listAssignableStaff() =>
      caller.callServerEndpoint<List<_i8xexyi8.CampusUserProfile>>(
        'userProfile',
        'listAssignableStaff',
        {},
      );

  /// Lists all registered CampusFix users in the caller's campus workspace
  /// (students, technicians, admins, and superadmins) with optional role and
  /// search filtering (admin-only).
  _ida.Future<List<_i8xexyi8.CampusUserProfile>> listUsers({
    String? role,
    String? query,
  }) => caller.callServerEndpoint<List<_i8xexyi8.CampusUserProfile>>(
    'userProfile',
    'listUsers',
    {
      'role': role,
      'query': query,
    },
  );

  /// Promotes or demotes a user's role across `STUDENT`, `TECHNICIAN`, `ADMIN`,
  /// and `SUPER_ADMIN`. Records an immutable [RoleAuditLog] entry and revokes
  /// existing sessions immediately.
  _ida.Future<_i8xexyi8.CampusUserProfile> setUserRole(
    _isc.UuidValue targetAuthUserId,
    String role, {
    String? reason,
  }) => caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
    'userProfile',
    'setUserRole',
    {
      'targetAuthUserId': targetAuthUserId,
      'role': role,
      'reason': reason,
    },
  );

  /// Suspends (`blocked: true`) or restores (`blocked: false`) a user account
  /// and records an immutable governance audit entry.
  _ida.Future<_i8xexyi8.CampusUserProfile> setUserBlocked(
    _isc.UuidValue targetAuthUserId,
    bool blocked, {
    String? reason,
  }) => caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
    'userProfile',
    'setUserBlocked',
    {
      'targetAuthUserId': targetAuthUserId,
      'blocked': blocked,
      'reason': reason,
    },
  );

  /// Assigns or clears a staff member's operational department and records an
  /// immutable governance audit entry.
  _ida.Future<_i8xexyi8.CampusUserProfile> setUserDepartment(
    _isc.UuidValue targetAuthUserId,
    int? departmentId,
  ) => caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
    'userProfile',
    'setUserDepartment',
    {
      'targetAuthUserId': targetAuthUserId,
      'departmentId': departmentId,
    },
  );

  /// Returns recent immutable governance audit entries (admin-only, scoped to
  /// the caller's active campus workspace).
  _ida.Future<List<_ij48c5ym.RoleAuditLog>> listRoleAuditLogs({
    required int limit,
    required int offset,
  }) => caller.callServerEndpoint<List<_ij48c5ym.RoleAuditLog>>(
    'userProfile',
    'listRoleAuditLogs',
    {
      'limit': limit,
      'offset': offset,
    },
  );
}

/// Secure media attachment endpoint backed by Serverpod's private CloudStorage
/// (DatabaseCloudStorage locally and GCP signed URLs on Serverpod Cloud).
/// {@category Endpoint}
class EndpointAttachment extends _isc.EndpointRef {
  EndpointAttachment(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'attachment';

  /// Validates complaint access and file constraints, then returns a short-lived
  /// signed/direct [AttachmentUploadRequest] for `FileUploader`.
  _ida.Future<_i8fgpzb9.AttachmentUploadRequest> requestUploadUrl(
    int issueId,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) => caller.callServerEndpoint<_i8fgpzb9.AttachmentUploadRequest>(
    'attachment',
    'requestUploadUrl',
    {
      'issueId': issueId,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'kind': kind,
    },
  );

  /// Verifies that the direct upload finished in cloud storage, persists the
  /// [IssueAttachment] record, and logs an audit entry in complaint history.
  _ida.Future<_izsj65mf.IssueAttachment> confirmUpload(
    int issueId,
    String storagePath,
    String fileName,
    String mimeType,
    int sizeBytes,
    String kind,
  ) => caller.callServerEndpoint<_izsj65mf.IssueAttachment>(
    'attachment',
    'confirmUpload',
    {
      'issueId': issueId,
      'storagePath': storagePath,
      'fileName': fileName,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'kind': kind,
    },
  );

  /// Lists attachments for [issueId] when the caller is allowed to view it.
  _ida.Future<List<_izsj65mf.IssueAttachment>> listForIssue(int issueId) =>
      caller.callServerEndpoint<List<_izsj65mf.IssueAttachment>>(
        'attachment',
        'listForIssue',
        {'issueId': issueId},
      );

  /// Returns a temporary signed/authorized download URL for [attachmentId].
  _ida.Future<String> getDownloadUrl(int attachmentId) =>
      caller.callServerEndpoint<String>(
        'attachment',
        'getDownloadUrl',
        {'attachmentId': attachmentId},
      );

  /// Removes [attachmentId] from cloud storage and database when permitted.
  _ida.Future<bool> deleteAttachment(int attachmentId) =>
      caller.callServerEndpoint<bool>(
        'attachment',
        'deleteAttachment',
        {'attachmentId': attachmentId},
      );
}

/// Secure CampusFix complaint management endpoint with server-side RBAC,
/// ownership enforcement, input validation, and `complaint_status_history`.
/// {@category Endpoint}
class EndpointCampusIssue extends _isc.EndpointRef {
  EndpointCampusIssue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'campusIssue';

  /// Creates a new campus complaint owned by the authenticated caller,
  /// automatically routing to a department and assigning SLA deadlines.
  _ida.Future<_ixu0xthh.CampusIssue> create(
    String title,
    String description,
    String category,
    String location, {
    String? priority,
  }) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'create',
    {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'priority': priority,
    },
  );

  /// Returns up to 3 active open complaints with matching location or title
  /// keywords so students can upvote existing campus issues instead of filing
  /// duplicates.
  _ida.Future<List<_ichqjx4b.SimilarIssueHint>> findSimilarIssues(
    String title,
    String location,
  ) => caller.callServerEndpoint<List<_ichqjx4b.SimilarIssueHint>>(
    'campusIssue',
    'findSimilarIssues',
    {
      'title': title,
      'location': location,
    },
  );

  /// Toggles an upvote ("Me Too") for an active complaint and updates the
  /// complaint's persisted `upvoteCount`.
  _ida.Future<_ixu0xthh.CampusIssue> toggleUpvote(int issueId) =>
      caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
        'campusIssue',
        'toggleUpvote',
        {'issueId': issueId},
      );

  /// Allows the owning student to submit a 1–5 star resolution satisfaction
  /// rating after a complaint has been resolved.
  _ida.Future<_ixu0xthh.CampusIssue> submitSatisfactionRating(
    int issueId,
    int rating, {
    String? comment,
  }) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'submitSatisfactionRating',
    {
      'issueId': issueId,
      'rating': rating,
      'comment': comment,
    },
  );

  /// Allows the owning student to reopen a resolved complaint within the 7-day
  /// post-resolution window.
  _ida.Future<_ixu0xthh.CampusIssue> reopenIssue(
    int issueId,
    String reason,
  ) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'reopenIssue',
    {
      'issueId': issueId,
      'reason': reason,
    },
  );

  /// Preserved `list` signature: Admins see all complaints in their campus;
  /// Students see only their own complaints. Results are ordered newest-first.
  _ida.Future<List<_ixu0xthh.CampusIssue>> list() =>
      caller.callServerEndpoint<List<_ixu0xthh.CampusIssue>>(
        'campusIssue',
        'list',
        {},
      );

  /// Lists complaints owned by the authenticated student with optional filters.
  _ida.Future<List<_ixu0xthh.CampusIssue>> listMyIssues({
    String? status,
    String? category,
    String? location,
    String? query,
  }) => caller.callServerEndpoint<List<_ixu0xthh.CampusIssue>>(
    'campusIssue',
    'listMyIssues',
    {
      'status': status,
      'category': category,
      'location': location,
      'query': query,
    },
  );

  /// Admin-only complaint listing with filtering and pagination.
  _ida.Future<List<_ixu0xthh.CampusIssue>> listAll({
    String? status,
    String? category,
    String? location,
    String? query,
    required int limit,
    required int offset,
  }) => caller.callServerEndpoint<List<_ixu0xthh.CampusIssue>>(
    'campusIssue',
    'listAll',
    {
      'status': status,
      'category': category,
      'location': location,
      'query': query,
      'limit': limit,
      'offset': offset,
    },
  );

  /// Operations paginated listing returning safe display names (no student
  /// emails or credentials) plus department labels and server pagination.
  /// Technicians automatically receive only issues assigned to them or queued
  /// in their assigned department.
  _ida.Future<_i51xq7n1.AdminIssuePage> listAllDetailed({
    String? status,
    String? category,
    String? location,
    String? query,
    String? priority,
    int? departmentId,
    required bool onlyUnassigned,
    required bool onlyAssigned,
    required bool openOnly,
    bool? onlySlaBreached,
    _isc.UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
    String? sortBy,
    required int limit,
    required int offset,
  }) => caller.callServerEndpoint<_i51xq7n1.AdminIssuePage>(
    'campusIssue',
    'listAllDetailed',
    {
      'status': status,
      'category': category,
      'location': location,
      'query': query,
      'priority': priority,
      'departmentId': departmentId,
      'onlyUnassigned': onlyUnassigned,
      'onlyAssigned': onlyAssigned,
      'openOnly': openOnly,
      'onlySlaBreached': onlySlaBreached,
      'assignedAdminId': assignedAdminId,
      'startDate': startDate,
      'endDate': endDate,
      'sortBy': sortBy,
      'limit': limit,
      'offset': offset,
    },
  );

  /// Returns complaint details with status history.
  ///
  /// Admins/SuperAdmins can access any complaint. Technicians can access
  /// issues in their department or assigned to them. Students can access
  /// complaints they own (`studentId == authUserId`) or active public campus
  /// issues surfaced via duplicate/upvote workflows.
  _ida.Future<_ifknkv1q.CampusIssueDetail> getDetail(int id) =>
      caller.callServerEndpoint<_ifknkv1q.CampusIssueDetail>(
        'campusIssue',
        'getDetail',
        {'id': id},
      );

  /// Admin-only assignment of a complaint to an administrator or technician
  /// (or null to unassign). Records `firstResponseAt` and an audit entry.
  _ida.Future<_ixu0xthh.CampusIssue> assign(
    int id,
    _isc.UuidValue? adminId,
  ) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'assign',
    {
      'id': id,
      'adminId': adminId,
    },
  );

  /// Admin-only department reassignment.
  _ida.Future<_ixu0xthh.CampusIssue> reassignDepartment(
    int id,
    int departmentId, {
    String? remarks,
  }) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'reassignDepartment',
    {
      'id': id,
      'departmentId': departmentId,
      'remarks': remarks,
    },
  );

  /// Operations staff status update enforcing allowed transitions, technician
  /// department authorization, and `complaint_status_history` recording.
  _ida.Future<_ixu0xthh.CampusIssue> updateStatus(
    int id,
    String newStatus, {
    String? remarks,
  }) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'updateStatus',
    {
      'id': id,
      'newStatus': newStatus,
      'remarks': remarks,
    },
  );

  /// Operations staff endpoint to append resolution remarks without changing
  /// status.
  _ida.Future<_ixu0xthh.CampusIssue> addRemark(
    int id,
    String remark,
  ) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'addRemark',
    {
      'id': id,
      'remark': remark,
    },
  );

  /// Lists active operational departments in the caller's campus (staff-only).
  _ida.Future<List<_i9ykpppj.CampusDepartment>> listDepartments() =>
      caller.callServerEndpoint<List<_i9ykpppj.CampusDepartment>>(
        'campusIssue',
        'listDepartments',
        {},
      );

  /// Lists configured SLA policies in the caller's campus (admin-only).
  _ida.Future<List<_iwh0sfac.SlaPolicy>> listSlaPolicies() =>
      caller.callServerEndpoint<List<_iwh0sfac.SlaPolicy>>(
        'campusIssue',
        'listSlaPolicies',
        {},
      );

  /// Updates an SLA policy for a category + priority pair (admin-only).
  _ida.Future<_iwh0sfac.SlaPolicy> upsertSlaPolicy({
    required String category,
    required String priority,
    required int firstResponseMinutes,
    required int resolutionMinutes,
    required int escalateUnassignedMinutes,
  }) => caller.callServerEndpoint<_iwh0sfac.SlaPolicy>(
    'campusIssue',
    'upsertSlaPolicy',
    {
      'category': category,
      'priority': priority,
      'firstResponseMinutes': firstResponseMinutes,
      'resolutionMinutes': resolutionMinutes,
      'escalateUnassignedMinutes': escalateUnassignedMinutes,
    },
  );

  /// Triggers an immediate SLA scan across open complaints in the caller's campus (admin-only).
  _ida.Future<int> runSlaScanNow() => caller.callServerEndpoint<int>(
    'campusIssue',
    'runSlaScanNow',
    {},
  );

  /// Admin-only soft delete preserving the complaint row and all
  /// `complaint_status_history` audit records intact.
  _ida.Future<_ixu0xthh.CampusIssue> softDelete(
    int id, {
    String? reason,
  }) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'softDelete',
    {
      'id': id,
      'reason': reason,
    },
  );

  /// Staff aggregate statistics across all active (non-deleted) complaints.
  _ida.Future<_i0zywc9x.CampusIssueStats> getStats() =>
      caller.callServerEndpoint<_i0zywc9x.CampusIssueStats>(
        'campusIssue',
        'getStats',
        {},
      );
}

/// A small database-backed API for collecting and discovering project ideas.
/// {@category Endpoint}
class EndpointIdea extends _isc.EndpointRef {
  EndpointIdea(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'idea';

  /// Stores an idea and returns the saved database row.
  _ida.Future<_i4mk3fat.Idea> create(
    String title,
    String category,
  ) => caller.callServerEndpoint<_i4mk3fat.Idea>(
    'idea',
    'create',
    {
      'title': title,
      'category': category,
    },
  );

  /// Lists the most recently created ideas.
  _ida.Future<List<_i4mk3fat.Idea>> list() =>
      caller.callServerEndpoint<List<_i4mk3fat.Idea>>(
        'idea',
        'list',
        {},
      );

  /// Returns a saved idea, creating a seed idea on an empty database.
  _ida.Future<_i4mk3fat.Idea> random() =>
      caller.callServerEndpoint<_i4mk3fat.Idea>(
        'idea',
        'random',
        {},
      );
}

/// Real-time Serverpod streaming endpoint and user notification preferences /
/// FCM device-token management endpoint.
/// {@category Endpoint}
class EndpointNotification extends _isc.EndpointRef {
  EndpointNotification(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'notification';

  /// Streams live [CampusIssueEvent] updates scoped strictly by role,
  /// assigned department, and complaint ownership.
  _ida.Stream<_iac3ddvp.CampusIssueEvent> watchUpdates() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_iac3ddvp.CampusIssueEvent>,
        _iac3ddvp.CampusIssueEvent
      >(
        'notification',
        'watchUpdates',
        {},
        {},
      );

  /// Returns the caller's notification preferences (creating defaults if none).
  _ida.Future<_in4n0rfj.UserNotificationPreference> getPreferences() =>
      caller.callServerEndpoint<_in4n0rfj.UserNotificationPreference>(
        'notification',
        'getPreferences',
        {},
      );

  /// Updates the caller's Email, Push, and Real-Time notification preferences.
  _ida.Future<_in4n0rfj.UserNotificationPreference> updatePreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool realtimeEnabled,
  }) => caller.callServerEndpoint<_in4n0rfj.UserNotificationPreference>(
    'notification',
    'updatePreferences',
    {
      'emailEnabled': emailEnabled,
      'pushEnabled': pushEnabled,
      'realtimeEnabled': realtimeEnabled,
    },
  );

  /// Registers or refreshes an FCM device token for the authenticated user.
  _ida.Future<_iqrkxvxh.UserDeviceToken> registerDeviceToken(
    String fcmToken,
    String platform, {
    String? deviceLabel,
  }) => caller.callServerEndpoint<_iqrkxvxh.UserDeviceToken>(
    'notification',
    'registerDeviceToken',
    {
      'fcmToken': fcmToken,
      'platform': platform,
      'deviceLabel': deviceLabel,
    },
  );

  /// Deactivates an FCM device token owned by the caller (e.g., on sign-out).
  _ida.Future<bool> unregisterDeviceToken(String fcmToken) =>
      caller.callServerEndpoint<bool>(
        'notification',
        'unregisterDeviceToken',
        {'fcmToken': fcmToken},
      );
}

/// Multi-tenant campus resolution (public) and organization onboarding /
/// tenant configuration management (Admin / SuperAdmin).
/// {@category Endpoint}
class EndpointTenantConfig extends _isc.EndpointRef {
  EndpointTenantConfig(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'tenantConfig';

  /// Publicly resolves campus configuration from [slug] (`/c/<slug>`) or
  /// [host] subdomain (`mit.campusfix.app`), falling back to the default campus.
  _ida.Future<_iqzhvvzk.TenantPublicConfig> resolveCampus({
    String? host,
    String? slug,
  }) => caller.callServerEndpoint<_iqzhvvzk.TenantPublicConfig>(
    'tenantConfig',
    'resolveCampus',
    {
      'host': host,
      'slug': slug,
    },
  );

  /// Public directory of active campuses for onboarding and campus switching.
  _ida.Future<List<_iqzhvvzk.TenantPublicConfig>> listActiveCampuses() =>
      caller.callServerEndpoint<List<_iqzhvvzk.TenantPublicConfig>>(
        'tenantConfig',
        'listActiveCampuses',
        {},
      );

  /// Lists all provisioned campuses including inactive workspaces (`SUPER_ADMIN` only).
  _ida.Future<List<_ivmvwl31.Organization>> listAllOrganizations() =>
      caller.callServerEndpoint<List<_ivmvwl31.Organization>>(
        'tenantConfig',
        'listAllOrganizations',
        {},
      );

  /// Returns the caller's full active [Organization] settings (Admin-only).
  _ida.Future<_ivmvwl31.Organization> getMyOrganization() =>
      caller.callServerEndpoint<_ivmvwl31.Organization>(
        'tenantConfig',
        'getMyOrganization',
        {},
      );

  /// Provisions a new campus workspace (`SUPER_ADMIN` only) and immediately
  /// seeds its default departments and SLA policies.
  _ida.Future<_ivmvwl31.Organization> createOrganization({
    required String name,
    required String slug,
    String? allowedEmailDomains,
    required bool requireDomainMatch,
    required bool autoVerifyAllowedDomains,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
  }) => caller.callServerEndpoint<_ivmvwl31.Organization>(
    'tenantConfig',
    'createOrganization',
    {
      'name': name,
      'slug': slug,
      'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      'categories': categories,
      'buildings': buildings,
      'adminEmails': adminEmails,
      'primaryColorHex': primaryColorHex,
    },
  );

  /// Updates the caller's own campus settings (Admin-only). Only `SUPER_ADMIN`
  /// may toggle `isActive`.
  _ida.Future<_ivmvwl31.Organization> updateMyOrganization({
    String? name,
    String? allowedEmailDomains,
    bool? requireDomainMatch,
    bool? autoVerifyAllowedDomains,
    List<String>? categories,
    List<String>? buildings,
    List<String>? adminEmails,
    String? primaryColorHex,
    bool? isActive,
  }) => caller.callServerEndpoint<_ivmvwl31.Organization>(
    'tenantConfig',
    'updateMyOrganization',
    {
      'name': name,
      'allowedEmailDomains': allowedEmailDomains,
      'requireDomainMatch': requireDomainMatch,
      'autoVerifyAllowedDomains': autoVerifyAllowedDomains,
      'categories': categories,
      'buildings': buildings,
      'adminEmails': adminEmails,
      'primaryColorHex': primaryColorHex,
      'isActive': isActive,
    },
  );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointUserProfile userProfile = EndpointUserProfile(this);

  late final EndpointAttachment attachment = EndpointAttachment(this);

  late final EndpointCampusIssue campusIssue = EndpointCampusIssue(this);

  late final EndpointIdea idea = EndpointIdea(this);

  late final EndpointNotification notification = EndpointNotification(this);

  late final EndpointTenantConfig tenantConfig = EndpointTenantConfig(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'userProfile': userProfile,
    'attachment': attachment,
    'campusIssue': campusIssue,
    'idea': idea,
    'notification': notification,
    'tenantConfig': tenantConfig,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
