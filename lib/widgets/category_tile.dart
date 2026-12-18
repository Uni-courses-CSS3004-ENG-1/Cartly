import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/category.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Pastel square with a 3D icon, and the shelf name under it.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category});

  static const tileSize = 74.0;

  final ShopCategory category;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => context.push('/category/${category.id}'),
      child: Column(
        children: [
          Container(
            width: tileSize,
            height: tileSize,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.tint(category.tint),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Image.asset(
              category.image,
              fit: BoxFit.contain,
              semanticLabel: category.name,
            ),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              category.name,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One swipeable row of shelves, so products show up right away
/// instead of after three rows of tiles.
class CategoryStrip extends StatelessWidget {
  const CategoryStrip({super.key, required this.categories});

  final List<ShopCategory> categories;

  @override
  Widget build(BuildContext context) {
    // Room for the tile and the label, even with large system text.
    final labelHeight = MediaQuery.textScalerOf(context).scale(13) * 1.4;

    return SizedBox(
      height: CategoryTile.tileSize + 7 + labelHeight + 4,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: CategoryTile.tileSize + 4,
          child: CategoryTile(category: categories[index]),
        ),
      ),
    );
  }
}
