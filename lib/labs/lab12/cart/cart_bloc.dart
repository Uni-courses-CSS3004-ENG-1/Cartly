import 'package:flutter_bloc/flutter_bloc.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState(const [])) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    final items = [...state.items];
    final index = items.indexWhere((i) => i.product.id == event.product.id);

    if (index == -1) {
      items.add(CartItem(product: event.product));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    emit(CartState(items));
  }

  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    final items = state.items.where((i) => i.product.id != event.productId);
    emit(CartState(items.toList()));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(CartState(const []));
  }
}
