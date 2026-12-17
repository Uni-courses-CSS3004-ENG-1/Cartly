import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Products the user tapped the heart on (the "Saved" tab).
class SavedProvider extends ChangeNotifier {
  SavedProvider(this._storage) : _products = _storage.loadSaved();

  final StorageService _storage;
  final List<Product> _products;

  List<Product> get products => List.unmodifiable(_products);
  int get count => _products.length;

  bool isSaved(Product product) => _products.any((p) => p.id == product.id);

  void toggle(Product product) {
    if (isSaved(product)) {
      _products.removeWhere((p) => p.id == product.id);
    } else {
      _products.insert(0, product);
    }
    notifyListeners();
    _storage.saveSaved(_products);
  }
}
