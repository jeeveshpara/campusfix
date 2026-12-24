import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart';

/// [KeyValueStorage] backed by `FlutterSecureStorage` (Android Keystore-backed
/// AES-GCM storage on Android and WebCrypto encrypted storage on Flutter Web),
/// with an automatic in-memory fallback when platform channels or WebCrypto
/// are unavailable (such as headless widget tests).
class SecureKeyValueStorage implements KeyValueStorage {
  SecureKeyValueStorage({FlutterSecureStorage? secureStorage})
    : _secureStorage =
          secureStorage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            webOptions: WebOptions(
              dbName: 'CampusFixSecureStorage',
              publicKey: 'CampusFixAuth',
            ),
          );

  final FlutterSecureStorage _secureStorage;
  final Map<String, String> _memoryFallback = {};
  bool _useMemoryFallback = false;

  @override
  Future<String?> get(String key) async {
    if (_useMemoryFallback) return _memoryFallback[key];
    try {
      return await _secureStorage.read(key: key);
    } on MissingPluginException {
      _useMemoryFallback = true;
      return _memoryFallback[key];
    } on PlatformException {
      _useMemoryFallback = true;
      return _memoryFallback[key];
    } catch (_) {
      _useMemoryFallback = true;
      return _memoryFallback[key];
    }
  }

  @override
  Future<void> set(String key, String? value) async {
    if (_useMemoryFallback) {
      _writeMemory(key, value);
      return;
    }

    try {
      if (value == null) {
        await _secureStorage.delete(key: key);
      } else {
        await _secureStorage.write(key: key, value: value);
      }
    } on MissingPluginException {
      _useMemoryFallback = true;
      _writeMemory(key, value);
    } on PlatformException {
      _useMemoryFallback = true;
      _writeMemory(key, value);
    } catch (_) {
      _useMemoryFallback = true;
      _writeMemory(key, value);
    }
  }

  void _writeMemory(String key, String? value) {
    if (value == null) {
      _memoryFallback.remove(key);
    } else {
      _memoryFallback[key] = value;
    }
  }
}

class _RememberAwareStorageDelegate implements ClientAuthSuccessStorage {
  _RememberAwareStorageDelegate({
    required KeyValueStorage keyValueStorage,
    required String authSuccessStorageKey,
  }) : _storage = KeyValueClientAuthSuccessStorage(
         keyValueStorage: keyValueStorage,
         authSuccessStorageKey: authSuccessStorageKey,
       );

  final KeyValueClientAuthSuccessStorage _storage;
  bool persistToStorage = true;

  @override
  Future<AuthSuccess?> get() => _storage.get();

  @override
  Future<void> set(AuthSuccess? data) async {
    if (data == null || persistToStorage) {
      await _storage.set(data);
    } else {
      await _storage.set(null);
    }
  }
}

/// Persistent + cached [CachedClientAuthSuccessStorage] supporting both
/// persistent ("Remember me") and ephemeral in-memory sessions across browser
/// refreshes and Android cold restarts.
class CampusFixAuthStorage extends CachedClientAuthSuccessStorage {
  CampusFixAuthStorage._(this._delegate) : super(delegate: _delegate);

  factory CampusFixAuthStorage({
    KeyValueStorage? keyValueStorage,
    String authSuccessStorageKey = 'campusfix_auth_success_v1',
  }) {
    final delegate = _RememberAwareStorageDelegate(
      keyValueStorage: keyValueStorage ?? SecureKeyValueStorage(),
      authSuccessStorageKey: authSuccessStorageKey,
    );
    return CampusFixAuthStorage._(delegate);
  }

  final _RememberAwareStorageDelegate _delegate;

  bool get persistToStorage => _delegate.persistToStorage;

  /// Controls whether subsequent logins/token rotations are persisted to
  /// secure storage (`true`) or kept only for the active session (`false`).
  Future<void> setPersistenceEnabled(bool enabled) async {
    _delegate.persistToStorage = enabled;
    if (!enabled) {
      await _delegate.set(null);
    } else {
      final current = await get();
      if (current != null) {
        await _delegate.set(current);
      }
    }
  }
}
