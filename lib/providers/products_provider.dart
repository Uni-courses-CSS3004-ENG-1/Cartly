import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum LoadStatus { loading, success, error }

/// The product feed: Loading → Success, or Error with Retry.
///
/// Every successful download is cached on disk. With no internet the store
/// still opens with the cached list and shows a small "offline" banner.
class ProductsProvider extends ChangeNotifier {
  ProductsProvider(this._api, this._storage) {
    _products = _storage.loadProductsCache();
    if (_products.isNotEmpty) _status = LoadStatus.success;
  }

  final ApiService _api;
  final StorageService _storage;

  List<Product> _products = [];
  LoadStatus _status = LoadStatus.loading;
  String? _error;

  List<Product> get products => _products;
  LoadStatus get status => _status;
  String? get error => _error;

  /// We have products to show, but the last refresh failed.
  bool get isOffline => _error != null && _products.isNotEmpty;

  Future<void> load() async {
    _error = null;
    if (_products.isEmpty) {
      _status = LoadStatus.loading;
      notifyListeners();
    }

    try {
      _products = await _api.fetchProducts();
      _status = LoadStatus.success;
      _storage.saveProductsCache(_products);
    } on ApiException catch (e) {
      _error = e.message;
      _status = _products.isEmpty ? LoadStatus.error : LoadStatus.success;
    }
    notifyListeners();
  }

  Product? byId(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<Product> inCategory(ShopCategory category) =>
      _products.where((p) => category.contains(p.category)).toList();

  /// Best-rated products worth $50 or more.
  List<Product> get topRated {
    final list = _products.where((p) => p.price >= 50).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list.take(10).toList();
  }

  /// Biggest discounts first.
  List<Product> get deals {
    final list = [..._products]
      ..sort((a, b) => b.discountPercentage.compareTo(a.discountPercentage));
    return list.take(10).toList();
  }

  /// A different hero deal every day: a gadget worth $100+ with a real
  /// discount, picked from the top 7 by discount.
  Product? get dealOfTheDay {
    const heroShelves = {'phones', 'computers', 'audio', 'watches'};
    final list =
        _products
            .where((p) => p.price >= 100 && p.discount >= 5)
            .where((p) => heroShelves.contains(shelfOf(p.category)?.id))
            .toList()
          ..sort(
            (a, b) => b.discountPercentage.compareTo(a.discountPercentage),
          );
    if (list.isEmpty) return deals.isEmpty ? null : deals.first;
    list.removeRange(list.length.clamp(0, 7), list.length);
    if (list.isEmpty) return null;
    return list[DateTime.now().weekday % list.length];
  }
}
