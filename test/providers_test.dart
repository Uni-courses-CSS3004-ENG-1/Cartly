import 'package:cartly/models/product.dart';
import 'package:cartly/providers/cart_provider.dart';
import 'package:cartly/providers/products_provider.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cart counts items, totals and saves to disk', () async {
    final storage = await StorageService.init();
    final cart = CartProvider(storage);
    final phone = Product.fromJson(productJson(1, 'iPhone 13 Pro', 1000));

    cart.add(phone);
    cart.add(phone, quantity: 2);
    expect(cart.count, 3);
    expect(cart.subtotal, 3000);

    // A brand-new provider reads the same cart back from disk.
    final reopened = CartProvider(await StorageService.init());
    expect(reopened.count, 3);

    reopened.setQuantity(phone, 0);
    expect(reopened.isEmpty, isTrue);
  });

  test('products: loading → success, and the list is cached', () async {
    final storage = await StorageService.init();
    final products = ProductsProvider(fakeApi(), storage);
    expect(products.status, LoadStatus.loading);

    await products.load();
    expect(products.status, LoadStatus.success);
    expect(products.products, hasLength(2));
    expect(storage.loadProductsCache(), hasLength(2));
  });

  test('products: no internet and no cache → error', () async {
    final products = ProductsProvider(
      fakeApi(offline: true),
      await StorageService.init(),
    );
    await products.load();
    expect(products.status, LoadStatus.error);
    expect(products.error, 'No internet connection.');
  });

  test('products: no internet but a cache → offline success', () async {
    final storage = await StorageService.init();
    await ProductsProvider(fakeApi(), storage).load(); // fills the cache

    final offline = ProductsProvider(fakeApi(offline: true), storage);
    await offline.load();
    expect(offline.status, LoadStatus.success);
    expect(offline.isOffline, isTrue);
    expect(offline.products, hasLength(2));
  });
}
