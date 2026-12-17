import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';
import 'price_row.dart';
import 'product_image.dart';
import 'quick_add_button.dart';
import 'save_button.dart';

/// Grid card: photo tile, heart, discount, name, rating and price.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.heroPrefix = ''});

  final Product product;

  /// The same product can appear in two lists on one screen.
  /// A prefix keeps every Hero tag unique.
  final String heroPrefix;

  String get heroTag => '$heroPrefix-product-${product.id}';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Pressable(
      onTap: () => context.push('/product/${product.id}', extra: heroTag),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          boxShadow: context.isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x0F3A2A10),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: heroTag,
                      child: ProductImage(url: product.coverImage),
                    ),
                  ),
                  if (product.discount >= 1)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: DiscountChip(percent: product.discount),
                    ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: SaveButton(product: product, size: 34),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 2, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 3),
                  RatingLabel(rating: product.rating),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: PriceRow(product: product)),
                      QuickAddButton(product: product),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A responsive product grid: 2 columns on phones, more on wide screens.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.heroPrefix = ''});

  final List<Product> products;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisExtent: 276,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) =>
            ProductCard(product: products[index], heroPrefix: heroPrefix),
      ),
    );
  }
}
