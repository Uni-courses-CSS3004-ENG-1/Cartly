import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// "$1,099.99  $1,208.78" — the old price is struck through and simply
/// disappears when the row is too narrow, so it can never overflow.
class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.product,
    this.large = false,
    this.showOldPrice = true,
  });

  final Product product;
  final bool large;

  /// Cards show the old price next to the rating instead.
  final bool showOldPrice;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final showOld = showOldPrice && product.discount >= 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // The price shrinks a little instead of overflowing on tiny screens.
        Flexible(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              money(product.price),
              style: display(
                large ? 32 : 19,
                color: palette.brand,
                letterSpacing: large ? -0.8 : -0.3,
              ),
            ),
          ),
        ),
        if (showOld) ...[
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              money(product.oldPrice),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: TextStyle(
                fontSize: large ? 17 : 13,
                color: palette.muted,
                decoration: TextDecoration.lineThrough,
                decorationColor: palette.muted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Small red "-9%" pill.
class DiscountChip extends StatelessWidget {
  const DiscountChip({super.key, required this.percent, this.large = false});

  final int percent;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 8,
        vertical: large ? 4 : 3,
      ),
      decoration: const ShapeDecoration(
        color: AppColors.peach,
        shape: StadiumBorder(),
      ),
      child: Text(
        '-$percent%',
        style: TextStyle(
          color: AppColors.onPeach,
          fontSize: large ? 15 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// ★ 4.7  (137)
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating, this.reviews});

  final double rating;
  final int? reviews;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.star, size: 17),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.text,
          ),
        ),
        if (reviews != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviews)',
            style: TextStyle(fontSize: 13, color: palette.muted),
          ),
        ],
      ],
    );
  }
}
