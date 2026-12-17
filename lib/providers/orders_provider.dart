import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/storage_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._storage) : _orders = _storage.loadOrders();

  final StorageService _storage;
  final List<Order> _orders;

  List<Order> get orders => List.unmodifiable(_orders);

  Order place({
    required List<CartItem> items,
    required double total,
    required String address,
    required String delivery,
  }) {
    final now = DateTime.now();
    final order = Order(
      id: 'CT-${now.millisecondsSinceEpoch % 1000000}',
      items: List.of(items),
      total: total,
      date: now,
      address: address,
      delivery: delivery,
    );
    _orders.insert(0, order);
    notifyListeners();
    _storage.saveOrders(_orders);
    return order;
  }
}
