import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Everything Cartly saves on the device, in one place.
///
/// Settings are plain values. Lists (cart, saved, orders, the product
/// cache) are turned into JSON text with `jsonEncode` and read back with
/// `jsonDecode` + `fromJson`.
class StorageService {
  StorageService(this._prefs);

  static const darkModeKey = 'app_theme_dark_mode';
  static const userNameKey = 'user_display_name';
  static const emailKey = 'user_email';
  static const cartKey = 'cart_items';
  static const savedKey = 'saved_products';
  static const ordersKey = 'orders';
  static const productsCacheKey = 'products_cache';
  static const recentKey = 'recently_viewed';
  static const reviewsKey = 'my_reviews';
  static const defaultUserName = 'Guest';

  final SharedPreferences _prefs;

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Settings ---------------------------------------------------------------

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) => _prefs.setBool(darkModeKey, isDark);

  String loadUserName() => _prefs.getString(userNameKey) ?? defaultUserName;

  Future<void> saveUserName(String name) =>
      _prefs.setString(userNameKey, name.trim());

  String loadEmail() => _prefs.getString(emailKey) ?? '';

  Future<void> saveEmail(String email) =>
      _prefs.setString(emailKey, email.trim());

  // Store ------------------------------------------------------------------

  List<CartItem> loadCart() => _loadList(cartKey, CartItem.fromJson);

  Future<void> saveCart(List<CartItem> items) =>
      _saveList(cartKey, items.map((item) => item.toJson()));

  List<Product> loadSaved() => _loadList(savedKey, Product.fromJson);

  Future<void> saveSaved(List<Product> products) =>
      _saveList(savedKey, products.map((product) => product.toJson()));

  List<Order> loadOrders() => _loadList(ordersKey, Order.fromJson);

  Future<void> saveOrders(List<Order> orders) =>
      _saveList(ordersKey, orders.map((order) => order.toJson()));

  List<Product> loadRecent() => _loadList(recentKey, Product.fromJson);

  Future<void> saveRecent(List<Product> products) =>
      _saveList(recentKey, products.map((product) => product.toJson()));

  List<Review> loadMyReviews() => _loadList(reviewsKey, Review.fromJson);

  Future<void> saveMyReviews(List<Review> reviews) =>
      _saveList(reviewsKey, reviews.map((review) => review.toJson()));

  /// The last product list from the API, so the store works offline.
  List<Product> loadProductsCache() =>
      _loadList(productsCacheKey, Product.fromJson);

  Future<void> saveProductsCache(List<Product> products) =>
      _saveList(productsCacheKey, products.map((product) => product.toJson()));

  // Helpers ----------------------------------------------------------------

  List<T> _loadList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final text = _prefs.getString(key);
    if (text == null) return [];

    try {
      final list = jsonDecode(text) as List;
      return list
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // broken or old data: start fresh instead of crashing
    }
  }

  Future<void> _saveList(String key, Iterable<Map<String, dynamic>> items) =>
      _prefs.setString(key, jsonEncode(items.toList()));
}
