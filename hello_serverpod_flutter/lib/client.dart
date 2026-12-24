import 'dart:async';

import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

// When running on a physical device, pass:
// `--dart-define=SERVER_URL=https://api.example.com/`
// Otherwise, the URL is fetched from assets/config.json or defaults to
// http://$localhost:8080/.
final serverUrl = getServerUrl();

/// Global Serverpod RPC client configured with JWT session management.
late final Client client;

/// Global auth session manager backed by in-memory storage (no extra packages
/// required; compatible across Web and Android).
late final ClientAuthSessionManager authSessionManager;

class _InMemoryAuthSuccessStorage implements ClientAuthSuccessStorage {
  AuthSuccess? _cached;

  @override
  Future<AuthSuccess?> get() async => _cached;

  @override
  Future<void> set(AuthSuccess? data) async {
    _cached = data;
  }
}

Future<void> initializeClient() async {
  authSessionManager = ClientAuthSessionManager(
    storage: _InMemoryAuthSuccessStorage(),
  );

  client = Client(await serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authKeyProvider = authSessionManager;

  authSessionManager.setCaller(client.modules.serverpod_auth_core);
}
