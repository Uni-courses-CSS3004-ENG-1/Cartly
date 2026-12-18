import 'dart:convert';

import 'package:cartly/models/order.dart';
import 'package:cartly/models/product.dart';
import 'package:cartly/models/promo.dart';
import 'package:cartly/providers/recent_provider.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:cartly/widgets/delivery_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('promo codes', () {
    test('NARXOZ10 takes 10% off the items, typed in any case', () {
      final promo = findPromo(' narxoz10 ');
      expect(promo?.code, 'NARXOZ10');
      expect(promo!.discountFor(subtotal: 199.99, deliveryFee: 9.99), 20.0);
    });

    test('FREESHIP pays for delivery only', () {
      final promo = findPromo('FREESHIP')!;
      expect(promo.discountFor(subtotal: 500, deliveryFee: 9.99), 9.99);
      expect(promo.discountFor(subtotal: 500, deliveryFee: 0), 0);
    });

    test('an unknown code is rejected', () {
      expect(findPromo('FREE100'), isNull);
    });

    test('an order keeps its discount, and old orders still load', () {
      final order = Order.fromJson({
        'id': 'CT-2',
        'items': <Map<String, dynamic>>[],
        'subtotal': 100,
        'deliveryFee': 9.99,
        'date': '2026-12-18T10:30:00.000',
        'discount': 10,
        'promoCode': 'NARXOZ10',
      });
      expect(order.total, closeTo(99.99, 0.001));

      final again = Order.fromJson(order.toJson());
      expect(again.promoCode, 'NARXOZ10');
      expect(again.discount, 10);

      // Saved before promo codes existed: no discount, no crash.
      final old = Order.fromJson({
        'id': 'CT-1',
        'items': <Map<String, dynamic>>[],
        'total': 50,
        'date': '2026-12-01T10:00:00.000',
      });
      expect(old.discount, 0);
      expect(old.total, 50);
    });
  });

  testWidgets('applying NARXOZ10 at checkout lowers the total', (tester) async {
    // Small phone and large text: the promo row must not overflow.
    DeliveryMap.showTiles = false;
    tester.view.physicalSize = const Size(375, 667) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({
      'cart_items': jsonEncode([
        {'product': productJson(1, 'iPhone 13 Pro', 1000), 'quantity': 1},
      ]),
    });
    await tester.pumpWidget(await buildApp(initialLocation: '/checkout'));
    await settle(tester);
    expect(find.text(r'Place order · $1,000.00'), findsOneWidget);

    // Scroll the page itself: a drag in the middle would pan the map.
    final page = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    while (find.byKey(const Key('promoField')).evaluate().isEmpty) {
      page.position.jumpTo(page.position.pixels + 300);
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const Key('promoField')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('promoField')), 'oops');
    await tester.tap(find.byKey(const Key('applyPromo')));
    await settle(tester);
    expect(find.text('This code does not exist.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('promoField')), 'narxoz10');
    await tester.tap(find.byKey(const Key('applyPromo')));
    await settle(tester);
    expect(find.text('✓ 10% off your items'), findsOneWidget);
    expect(find.text(r'Place order · $900.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('recently viewed', () {
    test('newest first, no duplicates, at most 10, saved to disk', () async {
      final storage = await StorageService.init();
      final recent = RecentProvider(storage);
      Product product(int id) =>
          Product.fromJson(productJson(id, 'Phone $id', 100));

      recent.add(product(1));
      recent.add(product(2));
      recent.add(product(1)); // opened again → moves to the front
      expect(recent.products.map((p) => p.id), [1, 2]);

      for (var id = 3; id <= 14; id++) {
        recent.add(product(id));
      }
      expect(recent.products, hasLength(RecentProvider.maxItems));
      expect(recent.products.first.id, 14);

      // Kill & restart: a new provider reads the same list from disk.
      final reopened = RecentProvider(await StorageService.init());
      expect(reopened.products.first.id, 14);

      reopened.clear();
      expect(RecentProvider(await StorageService.init()).isEmpty, isTrue);
    });

    testWidgets('opening a product adds it to Home', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(await buildApp());
      await settle(tester);
      expect(find.byKey(const Key('recentRow')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(await buildApp(initialLocation: '/product/1'));
      await settle(tester);

      // Restart on Home: the product is in "Recently viewed".
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(await buildApp());
      await settle(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('recentRow')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('recentRow')), findsOneWidget);
    });
  });

  testWidgets('a review can be written and survives a restart', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(await buildApp(initialLocation: '/product/1'));
    await settle(tester);

    final write = find.byKey(const Key('writeReview'));
    await tester.scrollUntilVisible(
      write,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(write);
    await settle(tester);

    // Post stays off until there are stars and a comment.
    await tester.tap(find.byKey(const Key('star_4')));
    await tester.enterText(find.byKey(const Key('reviewField')), 'Love it');
    await tester.pump();
    await tester.tap(find.byKey(const Key('postReview')));
    await settle(tester);
    expect(find.text('Love it'), findsOneWidget);

    // Kill & restart: the review is still on the product page.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await buildApp(initialLocation: '/product/1'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Love it'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Guest · You'), findsOneWidget);
  });
}
