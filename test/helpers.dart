import 'dart:convert';

import 'package:cartly/app.dart';
import 'package:cartly/services/api_service.dart';
import 'package:cartly/services/secure_storage_service.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Two products in the same shape as the DummyJSON API.
/// Image URLs are empty so tests never touch the network.
Map<String, dynamic> productJson(int id, String title, num price) => {
  'id': id,
  'title': title,
  'description': 'A great $title.',
  'category': 'smartphones',
  'price': price,
  'discountPercentage': 10,
  'rating': 4.5,
  'stock': 20,
  'brand': 'Apple',
  'thumbnail': '',
  'images': <String>[],
  'reviews': <Map<String, dynamic>>[],
};

final fakeCatalog = {
  'products': [
    productJson(1, 'iPhone 13 Pro', 1099.99),
    productJson(2, 'iPhone X', 899), // an int price on purpose
  ],
};

/// API that answers like DummyJSON, or fails like a phone without Wi-Fi.
/// [isOffline] is asked on every request, so a test can "turn Wi-Fi on".
ApiService fakeApi({bool offline = false, bool Function()? isOffline}) {
  return ApiService(
    client: MockClient((request) async {
      if (isOffline?.call() ?? offline) throw const SocketExceptionLike();
      return http.Response(jsonEncode(fakeCatalog), 200);
    }),
  );
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}

Future<Widget> buildApp({
  ApiService? api,
  StorageService? storage,
  String initialLocation = '/',
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  return CartlyApp(
    storage: storage ?? await StorageService.init(),
    secure: SecureStorageService(),
    api: api ?? fakeApi(),
    initialLocation: initialLocation,
  );
}

void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Lets async work finish, without waiting for endless animations
/// (the deal countdown ticks every second).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
