import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/account_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/category_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/product_screen.dart';
import 'screens/receipt_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/shell_screen.dart';
import 'widgets/state_views.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// All screens and their URLs.
///
/// The five tabs live in a [StatefulShellRoute], so each tab keeps its own
/// scroll position. Product, checkout and orders open full screen above
/// the tabs.
/// Deep link: `narxoz://store/product/1` opens `/product/1`.
GoRouter buildRouter({String initialLocation = '/'}) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: initialLocation,
    // A wrong deep link shows a friendly page instead of a red error.
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.explore_off_rounded,
        title: 'Page not found',
        message: 'This link does not open anything in Cartly.',
        actionLabel: 'Go to Home',
        onAction: () => context.go('/'),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScreen(shell: shell),
        branches: [
          _tab('/', const HomeScreen()),
          _tab('/explore', const ExploreScreen()),
          _tab('/saved', const SavedScreen()),
          _tab('/cart', const CartScreen()),
          _tab('/account', const AccountScreen()),
        ],
      ),
      GoRoute(
        path: '/product/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => ProductScreen(
          productId: int.tryParse(state.pathParameters['id']!) ?? 0,
          heroTag: state.extra as String?,
        ),
      ),
      GoRoute(
        path: '/category/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            CategoryScreen(categoryId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-success/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            OrderSuccessScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/receipt/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ReceiptScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/auth',
        parentNavigatorKey: _rootKey,
        // Slides up from the bottom, like a sign-in screen on iOS.
        pageBuilder: (context, state) => MaterialPage(
          fullscreenDialog: true,
          child: AuthScreen(
            startWithSignUp: state.uri.queryParameters['mode'] == 'signup',
          ),
        ),
      ),
      GoRoute(
        path: '/orders',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const OrdersScreen(),
      ),
    ],
  );
}

StatefulShellBranch _tab(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
