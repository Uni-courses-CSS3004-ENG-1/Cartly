import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/category.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Pastel tile with a big 3D icon and the shelf name.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category});

  final ShopCategory category;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Pressable(
      onTap: () => context.push('/category/${category.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: context.tint(category.tint),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        child: Column(
          children: [
            Expanded(
              child: Image.asset(
                category.image,
                fit: BoxFit.contain,
                semanticLabel: category.name,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                category.name,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.title,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 4 tiles per row on phones, more on wider screens.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.categories});

  final List<ShopCategory> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 110,
        childAspectRatio: 0.86,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) =>
          CategoryTile(category: categories[index]),
    );
  }
}
