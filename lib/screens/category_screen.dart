import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/products_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final category = categoryById(categoryId);
    final products = context.watch<ProductsProvider>();

    if (category == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MessageView(
          icon: Icons.search_off_rounded,
          title: 'Category not found',
          message: 'This shelf does not exist.',
        ),
      );
    }

    final items = products.inCategory(category);

    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: switch (products.status) {
        LoadStatus.loading => const CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: LoadingBanner()),
            LoadingGrid(),
          ],
        ),
        LoadStatus.error => ErrorView(
          message: products.error ?? 'Could not load products.',
          onRetry: () => context.read<ProductsProvider>().load(),
        ),
        LoadStatus.success => RefreshIndicator.adaptive(
          onRefresh: () => context.read<ProductsProvider>().load(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ProductGrid(products: items, heroPrefix: 'category'),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      },
    );
  }
}
