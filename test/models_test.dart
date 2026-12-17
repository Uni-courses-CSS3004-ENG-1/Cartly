import 'package:cartly/models/cart_item.dart';
import 'package:cartly/models/order.dart';
import 'package:cartly/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('fromJson accepts an int price without crashing', () {
    final product = Product.fromJson(productJson(2, 'iPhone X', 899));
    expect(product.price, 899.0);
    expect(product.price, isA<double>());
  });

  test('fromJson fills safe defaults for missing fields', () {
    final product = Product.fromJson({'id': 7, 'price': 5});
    expect(product.title, '');
    expect(product.images, isEmpty);
    expect(product.rating, 0);
  });

  test('a cart item survives toJson → fromJson', () {
    final item = CartItem(
      product: Product.fromJson(productJson(1, 'iPhone 13 Pro', 1099.99)),
      quantity: 3,
    );
    final copy = CartItem.fromJson(item.toJson());
    expect(copy.product.title, 'iPhone 13 Pro');
    expect(copy.quantity, 3);
    expect(copy.total, closeTo(3299.97, 0.001));
  });

  test('old price is computed from the discount', () {
    final product = Product.fromJson(productJson(1, 'Phone', 90));
    expect(product.oldPrice, closeTo(100, 0.001));
  });

  test('an order keeps receipt data and map position after JSON', () {
    final order = Order(
      id: 'CT-1',
      items: [
        CartItem(
          product: Product.fromJson(productJson(1, 'iPhone 13 Pro', 1000)),
          quantity: 2,
        ),
      ],
      subtotal: 2000,
      deliveryFee: 9.99,
      deliveryName: 'Express',
      date: DateTime(2026, 12, 18, 10, 30),
      address: 'Abay Ave 10, Almaty',
      delivery: 'Sat, Dec 19',
      latitude: 43.2353,
      longitude: 76.9097,
    );
    final copy = Order.fromJson(order.toJson());
    expect(copy.total, closeTo(2009.99, 0.001));
    expect(copy.itemCount, 2);
    expect(copy.deliveryName, 'Express');
    expect(copy.hasLocation, isTrue);
  });
}
