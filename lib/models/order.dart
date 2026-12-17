import 'cart_item.dart';

/// A placed order. Saved to disk, so it survives an app restart.
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.address,
    required this.delivery,
  });

  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  final String address;
  final String delivery;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    items: (json['items'] as List)
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    address: json['address'] as String? ?? '',
    delivery: json['delivery'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((item) => item.toJson()).toList(),
    'total': total,
    'date': date.toIso8601String(),
    'address': address,
    'delivery': delivery,
  };
}
