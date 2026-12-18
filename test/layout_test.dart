import 'dart:convert';

import 'package:cartly/widgets/delivery_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Rubric: "Zero RenderFlex overflow on small/large screens".
/// Every screen is opened on a small and a large iPhone, with normal and
/// large text. Any overflow throws, and the test fails.
void main() {
  DeliveryMap.showTiles = false;

  const screens = [
    '/',
    '/explore',
    '/saved',
    '/cart',
    '/account',
    '/product/1',
    '/category/phones',
    '/checkout',
    '/orders',
    '/receipt/CT-1',
    '/order-success/CT-1',
    '/auth',
  ];

  const devices = {
    'iPhone SE': Size(375, 667),
    'iPhone 16 Pro Max': Size(440, 956),
  };

  final cart = jsonEncode([
    {'product': productJson(1, 'iPhone 13 Pro', 1099.99), 'quantity': 2},
    {'product': productJson(2, 'iPhone X', 899), 'quantity': 1},
  ]);
  final orders = jsonEncode([
    {
      'id': 'CT-1',
      'items': jsonDecode(cart),
      'subtotal': 3098.98,
      'deliveryFee': 9.99,
      'deliveryName': 'Express',
      'date': '2026-12-18T10:30:00.000',
      'address': 'Abay Ave 10, Almaty',
      'delivery': 'Sat, Dec 19',
      'discount': 309.9,
      'promoCode': 'NARXOZ10',
    },
  ]);

  for (final device in devices.entries) {
    for (final textScale in [1.0, 1.35]) {
      testWidgets('${device.key} · text ×$textScale · no overflow', (
        tester,
      ) async {
        tester.view.physicalSize = device.value * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        for (final screen in screens) {
          SharedPreferences.setMockInitialValues({
            'cart_items': cart,
            'orders': orders,
            'recently_viewed': jsonEncode([
              productJson(1, 'iPhone 13 Pro', 1099.99),
              productJson(2, 'iPhone X', 899),
            ]),
          });
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(await buildApp(initialLocation: screen));
          await settle(tester);

          expect(
            tester.takeException(),
            isNull,
            reason: '$screen on ${device.key} at text ×$textScale',
          );
        }
      });
    }
  }
}
