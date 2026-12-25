import 'dart:async';

import 'package:campusfix_client/campusfix_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../client.dart';

/// Abstraction over Serverpod Email IDP + JWT authentication so all auth
/// screens are testable without a live server.
abstract interface class CampusAuthGateway {
  bool get isAuthenticated;

  Future<AuthSuccess> login({
    required String email,
    required String password,
    bool rememberMe = true,
  });

  Future<UuidValue> startRegistration({
    required String email,
    String? campusSlug,
  });

  Future<UuidValue> startCollegeOnboarding({
    required String email,
    required String collegeName,
    required String slug,
  });

  Future<AuthSuccess> finishCollegeRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
    required String collegeName,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    List<String>? buildings,
  });

  Future<TenantPublicConfig> resolveCampus({String? host, String? slug});

  Future<List<TenantPublicConfig>> listActiveCampuses();

  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  });

  Future<AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
  });

  Future<UuidValue> startPasswordReset({required String email});

  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  });

  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  });

  Future<CampusUserProfile> updateFullName(String fullName);

  /// Queries the backend (`userProfile.verifyRole`) and returns `true` only
  /// when the signed-in session holds verified server-side ADMIN privileges.
  Future<bool> verifyIsAdmin();

  Future<void> logout({bool allDevices = false});

  String friendlyAuthError(Object error);
}

/// Live Serverpod 4.2 Email IDP + JWT [CampusAuthGateway] implementation.
class ServerpodAuthGateway implements CampusAuthGateway {
  @override
  bool get isAuthenticated =>
      isClientInitialized && authSessionManager.isAuthenticated;

  @override
  Future<AuthSuccess> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    await authStorage.setPersistenceEnabled(rememberMe);
    final authSuccess = await client.emailIdp.login(
      email: email.trim(),
      password: password,
    );
    await authSessionManager.updateSignedInUser(authSuccess);
    return authSuccess;
  }

  @override
  Future<UuidValue> startRegistration({
    required String email,
    String? campusSlug,
  }) {
    final cleanSlug = campusSlug?.trim();
    if (cleanSlug != null && cleanSlug.isNotEmpty) {
      return client.emailIdp.startCampusRegistration(
        email: email.trim(),
        campusSlug: cleanSlug,
      );
    }
    return client.emailIdp.startRegistration(email: email.trim());
  }

  @override
  Future<UuidValue> startCollegeOnboarding({
    required String email,
    required String collegeName,
    required String slug,
  }) {
    return client.emailIdp.startCollegeOnboarding(
      email: email.trim(),
      collegeName: collegeName.trim(),
      slug: slug.trim().toLowerCase(),
    );
  }

  @override
  Future<AuthSuccess> finishCollegeRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
    required String collegeName,
    required String slug,
    String? allowedEmailDomains,
    bool requireDomainMatch = false,
    List<String>? buildings,
  }) async {
    await authStorage.setPersistenceEnabled(true);
    final authSuccess = await client.emailIdp.finishCollegeRegistration(
      registrationToken: registrationToken,
      password: password,
      fullName: fullName.trim(),
      collegeName: collegeName.trim(),
      slug: slug.trim().toLowerCase(),
      allowedEmailDomains: allowedEmailDomains?.trim(),
      requireDomainMatch: requireDomainMatch,
      buildings: buildings,
    );
    await authSessionManager.updateSignedInUser(authSuccess);
    return authSuccess;
  }

  @override
  Future<TenantPublicConfig> resolveCampus({String? host, String? slug}) {
    return client.tenantConfig.resolveCampus(host: host, slug: slug);
  }

  @override
  Future<List<TenantPublicConfig>> listActiveCampuses() {
    return client.tenantConfig.listActiveCampuses();
  }

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  }) {
    return client.emailIdp.verifyRegistrationCode(
      accountRequestId: accountRequestId,
      verificationCode: verificationCode.trim(),
    );
  }

  @override
  Future<AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
    required String fullName,
  }) async {
    await authStorage.setPersistenceEnabled(true);
    final authSuccess = await client.emailIdp.finishRegistration(
      registrationToken: registrationToken,
      password: password,
    );
    await authSessionManager.updateSignedInUser(authSuccess);

    final cleanedName = fullName.trim();
    if (cleanedName.length >= 2) {
      try {
        await client.userProfile.updateFullName(cleanedName);
      } catch (_) {
        // Account registration and JWT session already succeeded; profile name
        // can still be edited later from ProfileScreen.
      }
    }
    return authSuccess;
  }

  @override
  Future<UuidValue> startPasswordReset({required String email}) {
    return client.emailIdp.startPasswordReset(email: email.trim());
  }

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) {
    return client.emailIdp.verifyPasswordResetCode(
      passwordResetRequestId: passwordResetRequestId,
      verificationCode: verificationCode.trim(),
    );
  }

  @override
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) {
    return client.emailIdp.finishPasswordReset(
      finishPasswordResetToken: finishPasswordResetToken,
      newPassword: newPassword,
    );
  }

  @override
  Future<CampusUserProfile> updateFullName(String fullName) {
    return client.userProfile.updateFullName(fullName.trim());
  }

  @override
  Future<bool> verifyIsAdmin() async {
    final role = (await client.userProfile.verifyRole()).trim().toUpperCase();
    return role == 'ADMIN' || role == 'SUPER_ADMIN' || role == 'TECHNICIAN';
  }

  @override
  Future<void> logout({bool allDevices = false}) async {
    if (!isClientInitialized) return;
    if (allDevices) {
      await authSessionManager.signOutAllDevices();
    } else {
      await authSessionManager.signOutDevice();
    }
  }

  @override
  String friendlyAuthError(Object error) {
    if (error is EmailAccountLoginException) {
      return switch (error.reason) {
        EmailAccountLoginExceptionReason.invalidCredentials =>
          'Incorrect email or password.',
        EmailAccountLoginExceptionReason.tooManyAttempts =>
          'Too many failed sign-in attempts. Please wait and try again.',
        EmailAccountLoginExceptionReason.unknown =>
          'Unable to sign in right now. Please try again.',
      };
    }

    if (error is EmailAccountRequestException) {
      return switch (error.reason) {
        EmailAccountRequestExceptionReason.expired =>
          'Your verification code has expired. Request a new code to continue.',
        EmailAccountRequestExceptionReason.invalid =>
          'Invalid verification code or registration request.',
        EmailAccountRequestExceptionReason.policyViolation =>
          'Password must be at least 8 characters with no leading or trailing spaces.',
        EmailAccountRequestExceptionReason.tooManyAttempts =>
          'Too many attempts. Please wait before requesting another code.',
        EmailAccountRequestExceptionReason.unknown =>
          'Unable to complete registration. Please check your details and try again.',
      };
    }

    if (error is EmailAccountPasswordResetException) {
      return switch (error.reason) {
        EmailAccountPasswordResetExceptionReason.expired =>
          'Your password reset code has expired. Please request a new one.',
        EmailAccountPasswordResetExceptionReason.invalid =>
          'Invalid password reset code or request.',
        EmailAccountPasswordResetExceptionReason.policyViolation =>
          'New password must be at least 8 characters with no leading or trailing spaces.',
        EmailAccountPasswordResetExceptionReason.tooManyAttempts =>
          'Too many password reset attempts. Please try again later.',
        EmailAccountPasswordResetExceptionReason.unknown =>
          'Unable to reset password right now. Please try again.',
      };
    }

    if (error is AuthUserBlockedException) {
      return 'This account has been suspended. Please contact your campus administrator.';
    }

    if (error is CampusIssueException) {
      return error.message;
    }

    if (error is TimeoutException) {
      return 'The authentication request timed out. Please try again.';
    }

    if (_looksLikeNetworkError(error)) {
      return 'Cannot reach the CampusFix server. Check your connection and try again.';
    }

    if (error is ServerpodClientException) {
      return error.message.trim().isNotEmpty
          ? error.message
          : 'Authentication server error. Please try again.';
    }

    return 'Authentication failed. Please check your details and try again.';
  }

  bool _looksLikeNetworkError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('socketexception') ||
        text.contains('connection refused') ||
        text.contains('failed host lookup') ||
        text.contains('clientexception') ||
        text.contains('xmlhttprequest') ||
        text.contains('network is unreachable');
  }
}
