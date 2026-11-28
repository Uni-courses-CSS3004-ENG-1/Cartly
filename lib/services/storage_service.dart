import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../labs/lab11/models/note_item.dart';

class StorageService {
  StorageService(this._prefs);

  static const darkModeKey = 'app_theme_dark_mode';
  static const userNameKey = 'user_display_name';
  static const notesKey = 'saved_notes_list';
  static const defaultUserName = 'Guest User';

  final SharedPreferences _prefs;

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) => _prefs.setBool(darkModeKey, isDark);

  String loadUserName() => _prefs.getString(userNameKey) ?? defaultUserName;

  Future<void> saveUserName(String name) =>
      _prefs.setString(userNameKey, name.trim());

  List<NoteItem> loadNotes() {
    final text = _prefs.getString(notesKey);
    if (text == null) return [];

    try {
      final list = jsonDecode(text) as List;
      return list.map((item) => NoteItem.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotes(List<NoteItem> notes) {
    final text = jsonEncode(notes.map((note) => note.toJson()).toList());
    return _prefs.setString(notesKey, text);
  }

  static const cartKey = 'shop_cart';
  static const wishlistKey = 'shop_wishlist';

  Map<int, int> loadCart() {
    final text = _prefs.getString(cartKey);
    if (text == null) return {};

    try {
      final map = jsonDecode(text) as Map<String, dynamic>;
      return map.map((id, qty) => MapEntry(int.parse(id), qty as int));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveCart(Map<int, int> cart) {
    final text = jsonEncode(cart.map((id, qty) => MapEntry('$id', qty)));
    return _prefs.setString(cartKey, text);
  }

  Set<int> loadWishlist() {
    final ids = _prefs.getStringList(wishlistKey) ?? [];
    return ids.map(int.parse).toSet();
  }

  Future<void> saveWishlist(Set<int> ids) =>
      _prefs.setStringList(wishlistKey, ids.map((id) => '$id').toList());
}
