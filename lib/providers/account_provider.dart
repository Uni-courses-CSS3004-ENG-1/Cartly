import 'package:flutter/foundation.dart';

import '../services/secure_storage_service.dart';
import '../services/storage_service.dart';

/// Who is shopping. The name and email live in SharedPreferences,
/// the session token lives encrypted in the Keychain (secure storage).
class AccountProvider extends ChangeNotifier {
  AccountProvider(this._storage, this._secure, [this._token])
    : _name = _storage.loadUserName(),
      _email = _storage.loadEmail();

  final StorageService _storage;
  final SecureStorageService _secure;

  String? _token;
  String _name;
  String _email;

  bool get isSignedIn => _token != null;
  String get name => isSignedIn ? _name : 'Guest';
  String get email => _email;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  /// Creates the account on this device and signs in.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _secure.saveAccount(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
    await _startSession(name: name, email: email);
  }

  /// Returns an error message, or null when the email and password match.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final account = await _secure.readAccount();
    if (account == null) return 'No account yet. Create one first.';
    if (account['email'] != email.trim().toLowerCase() ||
        account['password'] != password) {
      return 'Wrong email or password.';
    }
    await _startSession(
      name: account['name'] as String,
      email: account['email'] as String,
    );
    return null;
  }

  Future<void> _startSession({
    required String name,
    required String email,
  }) async {
    _token = 'cartly-${DateTime.now().millisecondsSinceEpoch}';
    _name = name.trim();
    _email = email.trim().toLowerCase();
    notifyListeners();
    await _secure.saveToken(_token!);
    await _storage.saveUserName(_name);
    await _storage.saveEmail(_email);
  }

  Future<void> signOut() async {
    _token = null;
    notifyListeners();
    await _secure.deleteToken();
  }
}
