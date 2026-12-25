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
import 'package:campusfix_client/src/protocol/campus_issues/admin_issue_page.dart'
    as _i51xq7n1;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue.dart'
    as _ixu0xthh;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue_detail.dart'
    as _ifknkv1q;
import 'package:campusfix_client/src/protocol/campus_issues/campus_issue_stats.dart'
    as _i0zywc9x;
import 'package:campusfix_client/src/protocol/campus_issues/campus_user_profile.dart'
    as _i8xexyi8;
import 'package:campusfix_client/src/protocol/ideas/idea.dart' as _i4mk3fat;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Email/password identity provider endpoint for CampusFix.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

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

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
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

  /// Returns the currently authenticated user's profile and authoritative role.
  _ida.Future<_i8xexyi8.CampusUserProfile> me() =>
      caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
        'userProfile',
        'me',
        {},
      );

  /// Returns the server-authoritative role (`STUDENT` or `ADMIN`).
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

  /// Lists all registered CampusFix users (students, admins, and superadmins)
  /// with optional role and search filtering (admin-only).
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

  /// Promotes or demotes a user's role across `STUDENT`, `ADMIN`, and
  /// `SUPER_ADMIN`.
  ///
  /// Regular `ADMIN` accounts may promote `STUDENT` users to `ADMIN` and
  /// demote other regular `ADMIN` users back to `STUDENT`, but cannot assign
  /// or modify `SUPER_ADMIN` accounts. `SUPER_ADMIN` accounts can transition
  /// other users across all roles (`STUDENT`, `ADMIN`, `SUPER_ADMIN`), subject
  /// to keeping at least one `SUPER_ADMIN` and respecting `superAdminEmails`.
  /// Revokes existing tokens and live auth sessions so role changes apply
  /// immediately.
  _ida.Future<_i8xexyi8.CampusUserProfile> setUserRole(
    _isc.UuidValue targetAuthUserId,
    String role,
  ) => caller.callServerEndpoint<_i8xexyi8.CampusUserProfile>(
    'userProfile',
    'setUserRole',
    {
      'targetAuthUserId': targetAuthUserId,
      'role': role,
    },
  );
}

/// Secure CampusFix complaint management endpoint with server-side RBAC,
/// ownership enforcement, input validation, and `complaint_status_history`.
/// {@category Endpoint}
class EndpointCampusIssue extends _isc.EndpointRef {
  EndpointCampusIssue(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'campusIssue';

  /// Creates a new campus complaint owned by the authenticated caller.
  _ida.Future<_ixu0xthh.CampusIssue> create(
    String title,
    String description,
    String category,
    String location,
  ) => caller.callServerEndpoint<_ixu0xthh.CampusIssue>(
    'campusIssue',
    'create',
    {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
    },
  );

  /// Preserved `list` signature: Admins see all complaints; Students see only
  /// their own complaints. Results are ordered newest-first.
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

  /// Admin-only paginated listing returning safe display names (no student
  /// emails or credentials) plus total matching count for server pagination.
  _ida.Future<_i51xq7n1.AdminIssuePage> listAllDetailed({
    String? status,
    String? category,
    String? location,
    String? query,
    required bool onlyUnassigned,
    required bool onlyAssigned,
    required bool openOnly,
    _isc.UuidValue? assignedAdminId,
    DateTime? startDate,
    DateTime? endDate,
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
      'onlyUnassigned': onlyUnassigned,
      'onlyAssigned': onlyAssigned,
      'openOnly': openOnly,
      'assignedAdminId': assignedAdminId,
      'startDate': startDate,
      'endDate': endDate,
      'limit': limit,
      'offset': offset,
    },
  );

  /// Returns complaint details with status history.
  ///
  /// Admins can access any complaint. Students can only access complaints they
  /// own (`studentId == authUserId`).
  _ida.Future<_ifknkv1q.CampusIssueDetail> getDetail(int id) =>
      caller.callServerEndpoint<_ifknkv1q.CampusIssueDetail>(
        'campusIssue',
        'getDetail',
        {'id': id},
      );

  /// Admin-only assignment of a complaint to an administrator (or null to
  /// unassign). Records an entry in `complaint_status_history`.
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

  /// Admin-only status update enforcing allowed transitions and recording a
  /// `complaint_status_history` audit row.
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

  /// Admin-only endpoint to append resolution remarks without changing status.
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

  /// Admin-only aggregate statistics across all active (non-deleted) complaints.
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

  late final EndpointCampusIssue campusIssue = EndpointCampusIssue(this);

  late final EndpointIdea idea = EndpointIdea(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'userProfile': userProfile,
    'campusIssue': campusIssue,
    'idea': idea,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
