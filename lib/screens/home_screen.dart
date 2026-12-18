import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../models/promo.dart';
import '../providers/account_provider.dart';
import '../providers/products_provider.dart';
import '../providers/recent_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/appear.dart';
import '../widgets/cartly_logo.dart';
import '../widgets/category_tile.dart';
import '../widgets/deal_card.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';
import '../widgets/recent_row.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();
    final recent = context.watch<RecentProvider>();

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
              ..._body(context, products, recent),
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
  List<Widget> _body(
    BuildContext context,
    ProductsProvider products,
    RecentProvider recent,
  ) {
    switch (products.status) {
      case LoadStatus.loading:
        return [
          const SliverToBoxAdapter(child: LoadingBanner()),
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
                  const CategoryStrip(categories: shopCategories),
                  PromoBanner(promo: promoCodes.first),
                ],
              ),
            ),
          ),
          if (!recent.isEmpty)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SectionHeader(
                    title: 'Recently viewed',
                    actionLabel: 'Clear',
                    // read: a tap only calls a method.
                    onSeeAll: () => context.read<RecentProvider>().clear(),
                  ),
                  RecentRow(products: recent.products),
                ],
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
    final hello = account.isSignedIn
        ? '${greeting()}, ${account.firstName}'
        : greeting();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CartlyLogo(height: 30),
              const Spacer(),
              Semantics(
                button: true,
                label: 'Account',
                child: GestureDetector(
                  onTap: () => context.go('/account'),
                  child: CircleAvatar(
                    radius: 21,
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
          const SizedBox(height: 16),
          Text(hello, style: display(26, color: palette.title, height: 1.1)),
          const SizedBox(height: 2),
          Text(
            'What are you shopping for today?',
            style: TextStyle(color: palette.muted, fontSize: 15),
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: Semantics(
        button: true,
        label: 'Search products',
        child: GestureDetector(
          onTap: () => context.go('/explore?focus=1'),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: palette.field,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: palette.title, size: 24),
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
      height: 288,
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
