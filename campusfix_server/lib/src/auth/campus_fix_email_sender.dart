import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Email purpose supported by CampusFix transactional email delivery.
enum CampusFixEmailPurpose {
  registration,
  passwordReset,
}

/// Optional custom HTTPS email API configuration for self-hosted deployments
/// outside Serverpod Cloud (which otherwise uses built-in
/// `ServerpodCloudEmailIdpConfig`).
class CustomEmailProviderConfig {
  const CustomEmailProviderConfig({
    required this.provider,
    required this.apiKey,
    required this.fromAddress,
  });

  final String provider;
  final String apiKey;
  final String fromAddress;
}

/// Resolves an optional custom HTTPS email provider (`resend`, `sendgrid`,
/// or `brevo`) from Serverpod passwords (`SERVERPOD_PASSWORD_*` /
/// `config/passwords.yaml`) or process environment variables.
CustomEmailProviderConfig? resolveCustomEmailConfig(
  Serverpod pod, {
  Map<String, String>? environment,
}) => resolveCustomEmailConfigFromLookup(
  pod.getPassword,
  environment: environment,
);

/// Pure lookup helper for resolving custom HTTPS email provider config.
CustomEmailProviderConfig? resolveCustomEmailConfigFromLookup(
  String? Function(String key) getPassword, {
  Map<String, String>? environment,
}) {
  final env = environment ?? Platform.environment;

  String? readSecret(String passwordKey, String envKey) {
    final fromPod = getPassword(passwordKey)?.trim();
    if (fromPod != null && fromPod.isNotEmpty) return fromPod;
    final fromEnv = env[envKey]?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return null;
  }

  final fromAddress = readSecret('emailFrom', 'CAMPUSFIX_EMAIL_FROM');
  if (fromAddress == null || !fromAddress.contains('@')) {
    return null;
  }

  final explicitProvider = readSecret(
    'emailProvider',
    'CAMPUSFIX_EMAIL_PROVIDER',
  )?.toLowerCase();

  final resendKey = readSecret('resendApiKey', 'RESEND_API_KEY');
  if (resendKey != null &&
      (explicitProvider == null || explicitProvider == 'resend')) {
    return CustomEmailProviderConfig(
      provider: 'resend',
      apiKey: resendKey,
      fromAddress: fromAddress,
    );
  }

  final sendgridKey = readSecret('sendgridApiKey', 'SENDGRID_API_KEY');
  if (sendgridKey != null &&
      (explicitProvider == null || explicitProvider == 'sendgrid')) {
    return CustomEmailProviderConfig(
      provider: 'sendgrid',
      apiKey: sendgridKey,
      fromAddress: fromAddress,
    );
  }

  final brevoKey = readSecret('brevoApiKey', 'BREVO_API_KEY');
  if (brevoKey != null &&
      (explicitProvider == null || explicitProvider == 'brevo')) {
    return CustomEmailProviderConfig(
      provider: 'brevo',
      apiKey: brevoKey,
      fromAddress: fromAddress,
    );
  }

  final genericKey = readSecret('emailApiKey', 'CAMPUSFIX_EMAIL_API_KEY');
  if (genericKey == null) return null;

  final provider = explicitProvider ?? 'resend';
  if (provider != 'resend' && provider != 'sendgrid' && provider != 'brevo') {
    return null;
  }

  return CustomEmailProviderConfig(
    provider: provider,
    apiKey: genericKey,
    fromAddress: fromAddress,
  );
}

/// Sends registration and password-reset verification emails over HTTPS via a
/// configured transactional email provider (`resend`, `sendgrid`, or `brevo`).
class CustomHttpEmailSender {
  CustomHttpEmailSender({
    required this.config,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null;

  final CustomEmailProviderConfig config;
  final http.Client _httpClient;
  final bool _ownsHttpClient;
  final Duration timeout;

  /// Sends a verification [code] to [email] for [purpose] via Serverpod [session].
  Future<void> sendVerificationCode(
    Session session, {
    required CampusFixEmailPurpose purpose,
    required String email,
    required String code,
  }) async {
    await sendEmail(
      purpose: purpose,
      email: email,
      code: code,
      log: (message, {isError = false, error, stackTrace}) {
        session.log(
          message,
          level: isError ? LogLevel.error : LogLevel.info,
          exception: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  /// Sends a verification [code] to [email] over HTTPS and returns `true` on
  /// a 2xx response. Errors are logged cleanly and never thrown.
  Future<bool> sendEmail({
    required CampusFixEmailPurpose purpose,
    required String email,
    required String code,
    void Function(
      String message, {
      bool isError,
      Object? error,
      StackTrace? stackTrace,
    })?
    log,
  }) async {
    final isRegistration = purpose == CampusFixEmailPurpose.registration;
    final subject = isRegistration
        ? 'CampusFix: Verify your email address'
        : 'CampusFix: Password reset verification code';
    final heading = isRegistration
        ? 'Verify your CampusFix account'
        : 'Reset your CampusFix password';
    final intro = isRegistration
        ? 'Use the verification code below to complete your CampusFix registration:'
        : 'Use the verification code below to reset your CampusFix password:';

    final textBody =
        '$heading\n\n$intro\n\n$code\n\n'
        'If you did not request this, you can safely ignore this message.';
    final htmlBody =
        '<div style="font-family:Inter,Arial,sans-serif;max-width:520px;margin:0 auto;padding:24px;">'
        '<h2 style="color:#3730A3;margin:0 0 12px;">$heading</h2>'
        '<p style="color:#334155;font-size:15px;line-height:1.5;">$intro</p>'
        '<div style="margin:20px 0;padding:16px;background:#F1F5F9;border-radius:8px;'
        'font-size:24px;font-weight:700;letter-spacing:4px;text-align:center;color:#0F172A;">'
        '${const HtmlEscape().convert(code)}'
        '</div>'
        '<p style="color:#64748B;font-size:13px;">'
        'If you did not request this, you can safely ignore this message.'
        '</p></div>';

    try {
      final request = _buildRequest(
        toEmail: email,
        subject: subject,
        textBody: textBody,
        htmlBody: htmlBody,
      );
      final response = await _httpClient
          .post(request.uri, headers: request.headers, body: request.body)
          .timeout(timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        log?.call(
          'Sent ${purpose.name} verification email via ${config.provider}.',
          isError: false,
        );
        return true;
      }

      log?.call(
        'Email provider ${config.provider} rejected ${purpose.name} email '
        '(HTTP ${response.statusCode}).',
        isError: true,
      );
      return false;
    } catch (error, stackTrace) {
      log?.call(
        'Failed to deliver ${purpose.name} email via ${config.provider}.',
        isError: true,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Sends a transactional status/assignment/SLA notification email over HTTPS.
  Future<bool> sendTransactionalEmail({
    required String email,
    required String subject,
    required String heading,
    required String bodyText,
    String? badgeLabel,
    void Function(
      String message, {
      bool isError,
      Object? error,
      StackTrace? stackTrace,
    })?
    log,
  }) async {
    final safeHeading = const HtmlEscape().convert(heading);
    final safeBody = const HtmlEscape()
        .convert(bodyText)
        .replaceAll('\n', '<br>');
    final safeBadge = badgeLabel != null
        ? '<span style="display:inline-block;padding:4px 10px;border-radius:999px;'
              'background:#DBEAFE;color:#1E40AF;font-size:12px;font-weight:700;margin-bottom:12px;">'
              '${const HtmlEscape().convert(badgeLabel)}</span>'
        : '';

    final htmlBody =
        '<div style="font-family:Inter,Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;">'
        '$safeBadge'
        '<h2 style="color:#0F172A;margin:0 0 12px;">$safeHeading</h2>'
        '<p style="color:#334155;font-size:15px;line-height:1.6;">$safeBody</p>'
        '<p style="color:#64748B;font-size:12px;margin-top:20px;">'
        'Sent automatically by CampusFix Operations. Manage email preferences inside CampusFix Settings.'
        '</p></div>';

    try {
      final request = _buildRequest(
        toEmail: email,
        subject: subject,
        textBody: '$heading\n\n$bodyText\n\n— CampusFix Operations',
        htmlBody: htmlBody,
      );
      final response = await _httpClient
          .post(request.uri, headers: request.headers, body: request.body)
          .timeout(timeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        log?.call(
          'Sent CampusFix notification email via ${config.provider}.',
          isError: false,
        );
        return true;
      }
      log?.call(
        'Email provider ${config.provider} rejected notification email '
        '(HTTP ${response.statusCode}).',
        isError: true,
      );
      return false;
    } catch (error, stackTrace) {
      log?.call(
        'Failed to deliver notification email via ${config.provider}.',
        isError: true,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  ({Uri uri, Map<String, String> headers, String body}) _buildRequest({
    required String toEmail,
    required String subject,
    required String textBody,
    required String htmlBody,
  }) {
    switch (config.provider) {
      case 'sendgrid':
        return (
          uri: Uri.parse('https://api.sendgrid.com/v3/mail/send'),
          headers: {
            'Authorization': 'Bearer ${config.apiKey}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'personalizations': [
              {
                'to': [
                  {'email': toEmail},
                ],
              },
            ],
            'from': {'email': _extractEmailAddress(config.fromAddress)},
            'subject': subject,
            'content': [
              {'type': 'text/plain', 'value': textBody},
              {'type': 'text/html', 'value': htmlBody},
            ],
          }),
        );
      case 'brevo':
        return (
          uri: Uri.parse('https://api.brevo.com/v3/smtp/email'),
          headers: {
            'api-key': config.apiKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'sender': {'email': _extractEmailAddress(config.fromAddress)},
            'to': [
              {'email': toEmail},
            ],
            'subject': subject,
            'textContent': textBody,
            'htmlContent': htmlBody,
          }),
        );
      case 'resend':
      default:
        return (
          uri: Uri.parse('https://api.resend.com/emails'),
          headers: {
            'Authorization': 'Bearer ${config.apiKey}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'from': config.fromAddress,
            'to': [toEmail],
            'subject': subject,
            'text': textBody,
            'html': htmlBody,
          }),
        );
    }
  }

  String _extractEmailAddress(String rawFrom) {
    final match = RegExp(r'<([^<>]+@[^<>]+)>').firstMatch(rawFrom);
    return (match?.group(1) ?? rawFrom).trim();
  }

  void dispose() {
    if (_ownsHttpClient) _httpClient.close();
  }
}
