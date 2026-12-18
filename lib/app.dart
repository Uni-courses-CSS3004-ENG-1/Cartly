import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/account_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/products_provider.dart';
import 'providers/recent_provider.dart';
import 'providers/reviews_provider.dart';
import 'providers/saved_provider.dart';
import 'providers/theme_provider.dart';
import 'router.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class CartlyApp extends StatefulWidget {
  const CartlyApp({
    super.key,
    required this.storage,
    required this.secure,
    required this.api,
    this.token,
    this.initialLocation = '/',
  });

  final StorageService storage;
  final SecureStorageService secure;
  final ApiService api;
  final String? token;

  /// Tests can start the app on any screen.
  final String initialLocation;

  @override
  State<CartlyApp> createState() => _CartlyAppState();
}

class _CartlyAppState extends State<CartlyApp> {
  // Created once, so hot reload and theme changes keep the current screen.
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storage = widget.storage;

    return MultiProvider(
      providers: [
        Provider.value(value: storage),
        Provider.value(value: widget.api),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => ProductsProvider(widget.api, storage)..load(),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(create: (_) => SavedProvider(storage)),
        ChangeNotifierProvider(create: (_) => RecentProvider(storage)),
        ChangeNotifierProvider(create: (_) => ReviewsProvider(storage)),
        ChangeNotifierProvider(create: (_) => OrdersProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => AccountProvider(storage, widget.secure, widget.token),
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp.router(
          title: 'Cartly',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: context.watch<ThemeProvider>().mode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
