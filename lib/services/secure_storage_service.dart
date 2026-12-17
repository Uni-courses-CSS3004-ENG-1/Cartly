import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted storage in the iOS Keychain / Android KeyStore.
///
/// Holds the session token and the account (email + password) that was
/// created on this device. Nothing secret goes into SharedPreferences.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'cartly_session_token';
  static const _accountKey = 'cartly_account';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _read(_tokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  /// The account saved on this device: {name, email, password}.
  Future<Map<String, dynamic>?> readAccount() async {
    final text = await _read(_accountKey);
    if (text == null) return null;
    return jsonDecode(text) as Map<String, dynamic>;
  }

  Future<void> saveAccount({
    required String name,
    required String email,
    required String password,
  }) => _storage.write(
    key: _accountKey,
    value: jsonEncode({'name': name, 'email': email, 'password': password}),
  );

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null; // Keychain not available (tests, simulator reset…)
    }
  }
}
