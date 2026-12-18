import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Explore lists every product, so the "+" button is on screen there.
Future<void> addIphoneFromExplore(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('exploreTab')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('quickAdd_1')));
  await settle(tester);
}

/// The "1" badge inside the Cart tab.
Finder cartBadge() => find.descendant(
  of: find.byKey(const Key('cartTab')),
  matching: find.text('1'),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home shows products from the API', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(await buildApp());
    await settle(tester);

    // The deal of the day changes daily, so accept either test product.
    expect(find.textContaining('iPhone'), findsWidgets);
  });

  testWidgets('shows a loading spinner before products arrive', (tester) async {
    usePhoneScreen(tester);
    // The first frame is drawn while the API request is still running.
    await tester.pumpWidget(await buildApp());

    expect(find.byKey(const Key('loadingSpinner')), findsOneWidget);
    await settle(tester);
    expect(find.byKey(const Key('loadingSpinner')), findsNothing);
  });

  testWidgets('error state has a Retry that recovers', (tester) async {
    usePhoneScreen(tester);
    var wifiOn = false;
    final api = fakeApi(isOffline: () => !wifiOn);
    await tester.pumpWidget(await buildApp(api: api));
    await settle(tester);

    expect(find.byKey(const Key('errorView')), findsOneWidget);

    wifiOn = true;
    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(find.byKey(const Key('errorView')), findsNothing);
    expect(find.textContaining('iPhone'), findsWidgets);
  });

  testWidgets('adding to cart updates the Cart tab badge', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(await buildApp());
    await settle(tester);

    await addIphoneFromExplore(tester);
    await settle(tester);

    expect(cartBadge(), findsOneWidget);
  });

  testWidgets('kill & restart keeps dark mode and the cart', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(await buildApp());
    await settle(tester);

    await addIphoneFromExplore(tester);
    await tester.tap(find.byKey(const Key('accountTab')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('darkModeSwitch')));
    await settle(tester);

    // Force-quit: throw the whole app away, then start it again from disk.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(await buildApp());
    await settle(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(cartBadge(), findsOneWidget);
  });
}
