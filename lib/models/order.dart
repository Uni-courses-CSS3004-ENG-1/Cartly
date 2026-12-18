import 'cart_item.dart';

/// A placed order. Saved to disk, so it survives an app restart.
/// Holds everything the receipt needs.
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.deliveryName,
    required this.date,
    required this.address,
    required this.delivery,
    this.latitude,
    this.longitude,
    this.discount = 0,
    this.promoCode,
  });

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final String deliveryName; // "Standard" or "Express"
  final DateTime date;
  final String address;
  final String delivery; // estimated arrival, e.g. "Mon, Dec 22"
  final double? latitude;
  final double? longitude;
  final double discount; // money taken off by a promo code
  final String? promoCode; // e.g. "NARXOZ10"

  double get total => subtotal + deliveryFee - discount;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  bool get hasLocation => latitude != null && longitude != null;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    items: (json['items'] as List)
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    subtotal: (json['subtotal'] as num? ?? json['total'] as num).toDouble(),
    deliveryFee: (json['deliveryFee'] as num? ?? 0).toDouble(),
    deliveryName: json['deliveryName'] as String? ?? 'Standard',
    date: DateTime.parse(json['date'] as String),
    address: json['address'] as String? ?? '',
    delivery: json['delivery'] as String? ?? '',
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    // Orders saved before promo codes existed have no discount.
    discount: (json['discount'] as num? ?? 0).toDouble(),
    promoCode: json['promoCode'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'deliveryName': deliveryName,
    'date': date.toIso8601String(),
    'address': address,
    'delivery': delivery,
    'latitude': latitude,
    'longitude': longitude,
    'discount': discount,
    'promoCode': promoCode,
  };
}
