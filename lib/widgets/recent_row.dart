import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'pressable.dart';
import 'product_image.dart';

/// Small horizontal cards for "Recently viewed" on Home.
class RecentRow extends StatelessWidget {
  const RecentRow({super.key, required this.products});

  static const cardWidth = 124.0;

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    // Photo + two lines of text, with room for large system text.
    final scaler = MediaQuery.textScalerOf(context);
    final height =
        cardWidth + 8 + scaler.scale(13) * 1.35 + scaler.scale(14) * 1.35 + 6;

    return SizedBox(
      key: const Key('recentRow'),
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => _RecentCard(product: products[index]),
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final heroTag = 'recent-product-${product.id}';

    return Pressable(
      onTap: () => context.push('/product/${product.id}', extra: heroTag),
      child: SizedBox(
        width: RecentRow.cardWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: RecentRow.cardWidth,
              child: Hero(
                tag: heroTag,
                child: ProductImage(
                  url: product.coverImage,
                  padding: const EdgeInsets.all(10),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.text,
              ),
            ),
            Text(
              money(product.price),
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
