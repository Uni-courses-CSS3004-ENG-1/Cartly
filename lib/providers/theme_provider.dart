import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Light / dark mode. The saved value is read in the constructor, which runs
/// before the first frame, so the app never flashes the wrong theme.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage) : _isDark = _storage.loadDarkMode();

  final StorageService _storage;
  bool _isDark;

  bool get isDark => _isDark;
  ThemeMode get mode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void setDark(bool value) {
    _isDark = value;
    notifyListeners(); // UI changes at once
    _storage.saveDarkMode(value); // then it is written to disk
  }
}
