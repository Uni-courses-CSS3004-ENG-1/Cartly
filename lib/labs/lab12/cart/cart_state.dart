import 'package:equatable/equatable.dart';

import '../../../shop/models/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  @override
  List<Object> get props => [product.id, quantity];
}

class CartState extends Equatable {
  CartState(List<CartItem> items)
    : items = List.unmodifiable(items),
      totalPrice = items.fold(0, (sum, item) => sum + item.total),
      count = items.fold(0, (sum, item) => sum + item.quantity);

  final List<CartItem> items;
  final double totalPrice;
  final int count;

  @override
  List<Object> get props => [items, totalPrice, count];
}
