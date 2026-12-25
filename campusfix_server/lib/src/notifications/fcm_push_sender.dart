import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Parsed Firebase Cloud Messaging service-account credentials for HTTP v1.
class FcmConfig {
  const FcmConfig({
    required this.projectId,
    required this.serviceAccountJson,
  });

  final String projectId;
  final String serviceAccountJson;
}

/// Resolves optional `fcmServiceAccountJson` from Serverpod passwords or
/// `CAMPUSFIX_FCM_SERVICE_ACCOUNT_JSON` environment variable.
FcmConfig? resolveFcmConfig(
  Serverpod pod, {
  Map<String, String>? environment,
}) => resolveFcmConfigFromLookup(pod.getPassword, environment: environment);

/// Pure lookup helper for resolving and validating FCM service-account JSON.
FcmConfig? resolveFcmConfigFromLookup(
  String? Function(String key) getPassword, {
  Map<String, String>? environment,
}) {
  final env = environment ?? Platform.environment;
  final raw =
      getPassword('fcmServiceAccountJson')?.trim() ??
      env['CAMPUSFIX_FCM_SERVICE_ACCOUNT_JSON']?.trim();
  if (raw == null || raw.isEmpty) return null;

  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    final projectId = (decoded['project_id'] as String?)?.trim() ?? '';
    final privateKey = (decoded['private_key'] as String?)?.trim() ?? '';
    final clientEmail = (decoded['client_email'] as String?)?.trim() ?? '';
    if (projectId.isEmpty || privateKey.isEmpty || clientEmail.isEmpty) {
      return null;
    }
    return FcmConfig(projectId: projectId, serviceAccountJson: raw);
  } on FormatException {
    return null;
  }
}

/// Result summary returned by [FcmPushSender.sendToTokens].
class FcmBatchResult {
  const FcmBatchResult({
    required this.sentCount,
    required this.invalidTokens,
  });

  final int sentCount;
  final List<String> invalidTokens;
}

/// Dispatches Firebase Cloud Messaging HTTP v1 notifications using Google
/// OAuth2 service-account authentication (`googleapis_auth`).
class FcmPushSender {
  FcmPushSender({
    required this.config,
    this.authorizedClient,
    this.timeout = const Duration(seconds: 15),
  });

  static const List<String> _fcmScopes = [
    'https://www.googleapis.com/auth/firebase.messaging',
  ];

  final FcmConfig config;
  final http.Client? authorizedClient;
  final Duration timeout;

  /// Sends [title] and [body] with [data] payload to each token in [tokens].
  /// Returns delivered count and any stale/unregistered tokens to deactivate.
  Future<FcmBatchResult> sendToTokens({
    required List<String> tokens,
    required String title,
    required String body,
    Map<String, String> data = const {},
    void Function(
      String message, {
      bool isError,
      Object? error,
      StackTrace? stackTrace,
    })?
    log,
  }) async {
    if (tokens.isEmpty) {
      return const FcmBatchResult(sentCount: 0, invalidTokens: []);
    }

    http.Client? ownedClient;
    final client =
        authorizedClient ??
        (ownedClient = await clientViaServiceAccount(
          ServiceAccountCredentials.fromJson(config.serviceAccountJson),
          _fcmScopes,
        ));

    final endpoint = Uri.parse(
      'https://fcm.googleapis.com/v1/projects/${config.projectId}/messages:send',
    );

    var sent = 0;
    final invalidTokens = <String>[];

    try {
      for (final token in tokens) {
        try {
          final response = await client
              .post(
                endpoint,
                headers: const {
                  'Content-Type': 'application/json; charset=UTF-8',
                },
                body: jsonEncode({
                  'message': {
                    'token': token,
                    'notification': {
                      'title': title,
                      'body': body,
                    },
                    'data': data,
                    'android': {
                      'priority': 'HIGH',
                      'notification': {
                        'channel_id': 'campusfix_updates',
                      },
                    },
                  },
                }),
              )
              .timeout(timeout);

          if (response.statusCode >= 200 && response.statusCode < 300) {
            sent++;
            continue;
          }

          if (response.statusCode == 404 ||
              (response.statusCode == 400 &&
                  response.body.contains('INVALID_ARGUMENT')) ||
              response.body.contains('UNREGISTERED')) {
            invalidTokens.add(token);
          }

          log?.call(
            'FCM delivery rejected message (HTTP ${response.statusCode}).',
            isError: true,
          );
        } catch (error, stackTrace) {
          log?.call(
            'FCM HTTP v1 request failed.',
            isError: true,
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
    } finally {
      ownedClient?.close();
    }

    return FcmBatchResult(sentCount: sent, invalidTokens: invalidTokens);
  }
}
