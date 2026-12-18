import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/state_views.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text('Cart', style: textTheme.displaySmall),
            ),
            Expanded(
              child: cart.isEmpty
                  ? MessageView(
                      image: 'assets/images/brand/mark.png',
                      title: 'Your cart is empty',
                      message:
                          'Products you add will wait for you here, '
                          'even after you close the app.',
                      actionLabel: 'Start shopping',
                      onAction: () => context.go('/'),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        for (final item in cart.items) _CartTile(item: item),
                        const SizedBox(height: 8),
                        _Summary(subtotal: cart.subtotal, count: cart.count),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                MediaQuery.paddingOf(context).bottom + 12,
              ),
              child: FilledButton(
                key: const Key('checkoutButton'),
                onPressed: () => context.push('/checkout'),
                child: Text('Checkout · ${money(cart.subtotal)}'),
              ),
            ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final product = item.product;

    // Swipe left to remove, with Undo.
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.sale,
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        final cart = context.read<CartProvider>();
        cart.remove(product);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed ${product.title}'),
              persist: false,
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => cart.add(product, quantity: item.quantity),
              ),
            ),
          );
      },
      child: GestureDetector(
        onTap: () => context.push('/product/${product.id}'),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(Radii.card),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: ProductImage(
                  url: product.thumbnail,
                  padding: const EdgeInsets.all(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      money(product.price),
                      style: TextStyle(color: palette.muted, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        QuantityStepper(
                          value: item.quantity,
                          height: 38,
                          allowZero: true,
                          max: product.stock.clamp(1, 99),
                          onChanged: (value) => context
                              .read<CartProvider>()
                              .setQuantity(product, value),
                        ),
                        const Spacer(),
                        Flexible(
                          child: FittedBox(
                            child: Text(
                              money(item.total),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.subtotal, required this.count});

  final double subtotal;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget row(String label, String value, {bool bold = false}) {
      final style = TextStyle(
        fontSize: bold ? 17 : 15,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: bold ? palette.text : palette.muted,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            Text(value, style: style),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(
        children: [
          row('Items ($count)', money(subtotal)),
          row('Delivery', 'At checkout'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(),
          ),
          row('Subtotal', money(subtotal), bold: true),
        ],
      ),
    );
  }
}
