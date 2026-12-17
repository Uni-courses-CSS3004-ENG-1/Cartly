import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';

/// Startup order matters:
/// 1. `ensureInitialized` lets plugins run before `runApp`.
/// 2. SharedPreferences and the Keychain token are read from disk.
/// 3. Only then the first frame is drawn, already in the saved theme,
///    with the saved cart, saved products and cached catalog.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.init();
  final secure = SecureStorageService();
  final token = await secure.readToken();

  runApp(
    CartlyApp(
      storage: storage,
      secure: secure,
      api: ApiService(),
      token: token,
    ),
  );
}
