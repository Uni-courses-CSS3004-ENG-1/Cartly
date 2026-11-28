import 'package:flutter_test/flutter_test.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:cartly/shop/app_state.dart';
import 'package:cartly/shop/data/catalog.dart';
import 'package:cartly/shop/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppState> freshApp([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues(saved);
    return AppState(await StorageService.init());
  }

  final phone = catalog.first;
  final shoe = catalog.last;

  test('adding to cart sums quantity and total, and saves it', () async {
    final app = await freshApp();
    app.addToCart(phone);
    app.addToCart(phone, 2);
    app.addToCart(shoe);

    expect(app.cartCount, 4);
    expect(app.cartTotal, closeTo(phone.price * 3 + shoe.price, 0.001));
    expect(app.storage.loadCart(), {phone.id: 3, shoe.id: 1});
  });

  test('quantity 0 removes the item', () async {
    final app = await freshApp();
    app.addToCart(phone);
    app.setQuantity(phone, 0);
    expect(app.cart, isEmpty);
  });

  test('cart and wishlist come back after a restart', () async {
    final first = await freshApp();
    first.addToCart(shoe, 2);
    first.toggleWish(phone);

    final again = AppState(await StorageService.init());
    expect(again.cart, {shoe.id: 2});
    expect(again.isWished(phone), isTrue);
  });

  test('placing an order empties the cart and records the order', () async {
    final app = await freshApp();
    app.addToCart(phone, 2);
    app.placeOrder();

    expect(app.cart, isEmpty);
    expect(app.orders.single.items, {phone.id: 2});
    expect(app.orders.single.total, closeTo(phone.price * 2, 0.001));
  });

  test('money adds thousands separators', () {
    expect(money(1999.99), '\$1,999.99');
    expect(money(5), '\$5.00');
  });
}
