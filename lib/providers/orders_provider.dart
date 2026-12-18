import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/storage_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._storage) : _orders = _storage.loadOrders();

  final StorageService _storage;
  final List<Order> _orders;

  List<Order> get orders => List.unmodifiable(_orders);

  Order? byId(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Order place({
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required String deliveryName,
    required String address,
    required String delivery,
    double? latitude,
    double? longitude,
    double discount = 0,
    String? promoCode,
  }) {
    final now = DateTime.now();
    final order = Order(
      id: 'CT-${now.millisecondsSinceEpoch % 1000000}',
      items: List.of(items),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      deliveryName: deliveryName,
      date: now,
      address: address,
      delivery: delivery,
      latitude: latitude,
      longitude: longitude,
      discount: discount,
      promoCode: promoCode,
    );
    _orders.insert(0, order);
    notifyListeners();
    _storage.saveOrders(_orders);
    return order;
  }
}
