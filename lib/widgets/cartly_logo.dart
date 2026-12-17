import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// The Cartly mark: a shopping bag with an embossed "c" and a price tag.
/// Vector (SVG), so it stays sharp at any size.
class CartlyMark extends StatelessWidget {
  const CartlyMark({super.key, this.size = 40, this.onDark = false});

  final double size;

  /// Cream version for emerald or dark backgrounds.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      onDark
          ? 'assets/images/brand/cartly_mark_cream.svg'
          : 'assets/images/brand/cartly_mark.svg',
      width: size,
      height: size,
      semanticsLabel: 'Cartly',
    );
  }
}

/// Mark + lowercase "cartly" wordmark, side by side.
class CartlyLogo extends StatelessWidget {
  const CartlyLogo({super.key, this.height = 36});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CartlyMark(size: height * 1.35, onDark: dark),
        SizedBox(width: height * 0.12),
        Text(
          'cartly',
          style: display(
            height * 0.82,
            weight: FontWeight.w800,
            color: dark ? AppColors.cream : AppColors.emerald,
            letterSpacing: -height * 0.04,
            height: 1,
          ),
        ),
      ],
    );
  }
}
