import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../providers/account_provider.dart';
import '../providers/products_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/appear.dart';
import '../widgets/category_tile.dart';
import '../widgets/deal_card.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          // Pull down to download the catalog again.
          onRefresh: () => context.read<ProductsProvider>().load(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              const SliverToBoxAdapter(child: Appear(child: _Header())),
              const SliverToBoxAdapter(
                child: Appear(
                  delay: Duration(milliseconds: 60),
                  child: _SearchBox(),
                ),
              ),
              ..._body(context, products),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.paddingOf(context).bottom + 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Loading → skeleton, Error → message with Retry, Success → the store.
  List<Widget> _body(BuildContext context, ProductsProvider products) {
    switch (products.status) {
      case LoadStatus.loading:
        return [
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          const LoadingGrid(),
        ];
      case LoadStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(
              message: products.error ?? 'Could not load products.',
              onRetry: () => context.read<ProductsProvider>().load(),
            ),
          ),
        ];
      case LoadStatus.success:
        final deal = products.dealOfTheDay;
        return [
          if (products.isOffline)
            SliverToBoxAdapter(
              child: OfflineBanner(
                onRetry: () => context.read<ProductsProvider>().load(),
              ),
            ),
          if (deal != null)
            SliverToBoxAdapter(
              child: Appear(
                delay: const Duration(milliseconds: 120),
                child: DealCard(product: deal),
              ),
            ),
          SliverToBoxAdapter(
            child: Appear(
              delay: const Duration(milliseconds: 180),
              child: Column(
                children: [
                  SectionHeader(
                    title: 'Categories',
                    onSeeAll: () => context.go('/explore'),
                  ),
                  const CategoryGrid(categories: shopCategories),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Appear(
              delay: const Duration(milliseconds: 240),
              child: Column(
                children: [
                  SectionHeader(
                    title: 'Top rated',
                    onSeeAll: () => context.go('/explore'),
                  ),
                  _ProductRow(products: products.topRated),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SectionHeader(title: 'Best deals')),
          ProductGrid(products: products.deals, heroPrefix: 'deals'),
        ];
    }
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    final palette = context.palette;
    final hello = account.isSignedIn ? 'Hi, ${account.firstName}' : 'Hi there';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset('assets/images/brand/logo.png', width: 38),
              ),
              const SizedBox(width: 9),
              Text('Cartly', style: display(26, color: palette.brand)),
              const Spacer(),
              Semantics(
                button: true,
                label: 'Account',
                child: GestureDetector(
                  onTap: () => context.go('/account'),
                  child: CircleAvatar(
                    radius: 23,
                    backgroundColor: account.isSignedIn
                        ? AppColors.peach
                        : palette.field,
                    child: account.isSignedIn
                        ? Text(
                            account.initials,
                            style: display(17, color: AppColors.onPeach),
                          )
                        : Icon(
                            Icons.person_outline_rounded,
                            color: palette.title,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            hello,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: palette.brand,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Fresh finds for you.',
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ],
      ),
    );
  }
}

/// Looks like a search field; tapping it opens the Explore tab.
class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Semantics(
        button: true,
        label: 'Search products',
        child: GestureDetector(
          onTap: () => context.go('/explore?focus=1'),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: palette.field,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: palette.title, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Search 150+ products',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.muted, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal list of product cards.
class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 276,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: 172,
          child: ProductCard(product: products[index], heroPrefix: 'top'),
        ),
      ),
    );
  }
}
