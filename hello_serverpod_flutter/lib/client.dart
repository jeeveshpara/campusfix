import 'dart:async';

import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'auth/persistent_auth_storage.dart';

// When running on a physical device or separate static web host, pass:
// `--dart-define=SERVER_URL=https://api.example.com/`
// Otherwise, the URL is fetched from assets/config.json or defaults to
// http://$localhost:8080/.
final serverUrl = getServerUrl();

/// Global Serverpod RPC client configured with JWT session management.
late final Client client;

/// Persistent auth storage (Android Keystore + Flutter WebCrypto localStorage).
late final CampusFixAuthStorage authStorage;

/// Global auth session manager backed by persistent [authStorage].
late final ClientAuthSessionManager authSessionManager;

bool _clientInitialized = false;

/// Whether [initializeClient] has completed (false during headless widget tests).
bool get isClientInitialized => _clientInitialized;

Future<void> initializeClient() async {
  if (_clientInitialized) return;

  authStorage = CampusFixAuthStorage();
  authSessionManager = ClientAuthSessionManager(
    storage: authStorage,
  );

  client = Client(await serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authKeyProvider = authSessionManager;

  authSessionManager.setCaller(client.modules.serverpod_auth_core);
  await authSessionManager.initialize(timeout: const Duration(seconds: 3));
  _clientInitialized = true;
}
