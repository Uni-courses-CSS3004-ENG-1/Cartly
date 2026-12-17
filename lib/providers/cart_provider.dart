import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// The shopping cart. Every change is saved to disk right away,
/// so the cart is still there after the app is killed and reopened.
class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) : _items = _storage.loadCart();

  final StorageService _storage;
  final List<CartItem> _items;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  /// Shown on the Cart tab badge.
  int get count => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.total);

  int quantityOf(Product product) {
    final index = _indexOf(product);
    return index == -1 ? 0 : _items[index].quantity;
  }

  void add(Product product, {int quantity = 1}) {
    setQuantity(product, quantityOf(product) + quantity);
  }

  void setQuantity(Product product, int quantity) {
    final index = _indexOf(product);
    if (quantity <= 0) {
      if (index != -1) _items.removeAt(index);
    } else if (index == -1) {
      _items.add(CartItem(product: product, quantity: quantity));
    } else {
      _items[index] = _items[index].copyWith(quantity: quantity);
    }
    _save();
  }

  void remove(Product product) => setQuantity(product, 0);

  void clear() {
    _items.clear();
    _save();
  }

  int _indexOf(Product product) =>
      _items.indexWhere((item) => item.product.id == product.id);

  void _save() {
    notifyListeners();
    _storage.saveCart(_items);
  }
}
