import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A product photo on the warm "plinth" tile.
/// Photos are cached on disk, so they still show offline.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.radius = Radii.tile,
    this.padding = const EdgeInsets.all(12),
  });

  final String url;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: palette.plinth,
        child: Padding(
          padding: padding,
          child: url.isEmpty
              ? _placeholder(palette)
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  fadeInDuration: const Duration(milliseconds: 200),
                  placeholder: (_, _) => const SizedBox.expand(),
                  errorWidget: (_, _, _) => _placeholder(palette),
                ),
        ),
      ),
    );
  }

  Widget _placeholder(Palette palette) =>
      Center(child: Icon(Icons.image_outlined, color: palette.muted, size: 28));
}
