import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';

/// Short confirmation after "Add to cart", with a shortcut to the cart.
void showAddedToCart(BuildContext context, Product product) {
  HapticFeedback.lightImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        'Added ${product.title}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      duration: const Duration(seconds: 2),
      // A SnackBar with an action stays until tapped unless persist is false.
      persist: false,
      action: SnackBarAction(
        label: 'View cart',
        onPressed: () => context.go('/cart'),
      ),
    ),
  );
}
