import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> openLab(WidgetTester tester, String tileKey) async {
  await tester.tap(find.byKey(const Key('accountTab')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('labsTile')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('labsTile')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(tileKey)));
  await tester.pumpAndSettle();
}

Future<void> openLab11(WidgetTester tester) => openLab(tester, 'lab11Tile');
