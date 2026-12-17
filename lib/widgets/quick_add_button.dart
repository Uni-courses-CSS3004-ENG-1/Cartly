import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import 'added_to_cart.dart';

/// Round "+" on product cards. Once the product is in the cart it turns
/// peach and shows how many, so the tap has a visible result on the card.
class QuickAddButton extends StatelessWidget {
  const QuickAddButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final quantity = context.watch<CartProvider>().quantityOf(product);
    final inCart = quantity > 0;

    return Semantics(
      button: true,
      label: inCart
          ? 'Add one more, $quantity in cart'
          : 'Add ${product.title} to cart',
      child: GestureDetector(
        key: Key('quickAdd_${product.id}'),
        onTap: product.inStock
            ? () {
                context.read<CartProvider>().add(product);
                showAddedToCart(context, product);
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: !product.inStock
                ? palette.plinth
                : inCart
                ? AppColors.peach
                : palette.brand,
            shape: BoxShape.circle,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: inCart
                ? Text(
                    '$quantity',
                    key: ValueKey(quantity),
                    style: const TextStyle(
                      color: AppColors.onPeach,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  )
                : Icon(
                    Icons.add_rounded,
                    key: const ValueKey('add'),
                    color: product.inStock ? palette.onBrand : palette.muted,
                    size: 24,
                  ),
          ),
        ),
      ),
    );
  }
}
