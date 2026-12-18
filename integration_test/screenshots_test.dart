import 'package:cartly/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

/// Drives the real app (live API) through every screen for the README.
/// Each `SHOT:name` line tells scripts/screenshots.sh to capture the
/// Simulator screen, then the test waits so the capture is stable:
///   scripts/screenshots.sh SIMULATOR_ID
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> wait(WidgetTester tester, [int seconds = 3]) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void go(WidgetTester tester, String location) {
    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).go(location);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await wait(tester, 2);
    debugPrint('SHOT:$name');
    await wait(tester, 3); // the script captures the screen now
  }

  testWidgets('README screenshots', (tester) async {
    app.main();
    await wait(tester, 8); // catalog + photos load

    await shot(tester, '01_home');

    go(tester, '/explore');
    await wait(tester);
    await tester.enterText(find.byKey(const Key('searchField')), 'iphone');
    await wait(tester, 4);
    await shot(tester, '02_explore_search');

    go(tester, '/category/phones');
    await shot(tester, '03_category');

    go(tester, '/product/123');
    await shot(tester, '04_product');
    await tester.tap(find.byKey(const Key('addToCart')));
    await wait(tester, 1);

    go(tester, '/product/78');
    await wait(tester);
    await tester.tap(find.byKey(const Key('addToCart')));
    await wait(tester, 1);

    go(tester, '/cart');
    await shot(tester, '05_cart');

    go(tester, '/checkout');
    await wait(tester, 4);
    await tester.enterText(find.byType(TextFormField).at(0), 'Abror');
    await tester.enterText(find.byType(TextFormField).at(1), 'Abay Ave 10');
    FocusManager.instance.primaryFocus?.unfocus();
    await shot(tester, '06_checkout');

    await tester.tap(find.byKey(const Key('placeOrder')));
    await wait(tester);
    await shot(tester, '07_order_placed');
    await tester.tap(find.byKey(const Key('viewReceipt')));
    await shot(tester, '08_receipt');

    go(tester, '/auth?mode=signup');
    await shot(tester, '09_sign_up');

    go(tester, '/account');
    await shot(tester, '10_account');

    await tester.tap(find.byKey(const Key('darkModeSwitch')));
    await wait(tester, 1);
    go(tester, '/');
    await shot(tester, '11_home_dark');
    go(tester, '/product/123');
    await shot(tester, '12_product_dark');

    // Leave the app in light mode.
    go(tester, '/account');
    await wait(tester, 1);
    await tester.tap(find.byKey(const Key('darkModeSwitch')));
    await wait(tester, 1);
  });
}
