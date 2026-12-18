import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Products the user opened last, newest first (the "Recently viewed" row
/// on Home). Saved to disk, so the row is still there after a restart.
class RecentProvider extends ChangeNotifier {
  RecentProvider(this._storage) : _products = _storage.loadRecent();

  static const maxItems = 10;

  final StorageService _storage;
  final List<Product> _products;

  List<Product> get products => List.unmodifiable(_products);
  bool get isEmpty => _products.isEmpty;

  /// Called when a product page opens. Moves the product to the front.
  void add(Product product) {
    _products
      ..removeWhere((p) => p.id == product.id)
      ..insert(0, product);
    if (_products.length > maxItems) {
      _products.removeRange(maxItems, _products.length);
    }
    _save();
  }

  void clear() {
    _products.clear();
    _save();
  }

  void _save() {
    notifyListeners();
    _storage.saveRecent(_products);
  }
}
