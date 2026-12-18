import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../providers/products_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_tile.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

enum SortOrder {
  popular('Most popular'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  discount('Biggest discount');

  const SortOrder(this.label);
  final String label;
}

/// Search with debounce, category chips and sorting.
///
/// Typing waits 400 ms after the last key before calling the API,
/// so "iphone" makes one request instead of six.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _debounce = Duration(milliseconds: 400);

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;

  String _query = '';
  ShopCategory? _category;
  SortOrder _sort = SortOrder.popular;

  // Search request state: Loading → Success / Error with Retry.
  bool _searching = false;
  String? _searchError;
  List<Product> _results = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Home's search box opens /explore?focus=1 → show the keyboard.
    final wantsFocus = GoRouterState.of(context).uri.queryParameters['focus'];
    if (wantsFocus == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => _search(text));
  }

  Future<void> _search(String text) async {
    final query = text.trim();
    setState(() {
      _query = query;
      _searchError = null;
      _searching = query.isNotEmpty;
    });
    if (query.isEmpty) return;

    try {
      final results = await context.read<ApiService>().searchProducts(query);
      // Ignore old answers if the user kept typing.
      if (!mounted || query != _query) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    } on ApiException catch (e) {
      if (!mounted || query != _query) return;
      setState(() {
        _searchError = e.message;
        _searching = false;
      });
    }
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _searchError = null;
      _searching = false;
    });
  }

  List<Product> _visible(List<Product> all) {
    final source = _query.isEmpty ? all : _results;
    final list = source
        .where((p) => _category == null || _category!.contains(p.category))
        .toList();

    switch (_sort) {
      case SortOrder.popular:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOrder.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOrder.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOrder.discount:
        list.sort(
          (a, b) => b.discountPercentage.compareTo(a.discountPercentage),
        );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Text(
                    'Explore',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _searchField()),
              SliverToBoxAdapter(child: _chips()),
              ..._content(products),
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

  Widget _searchField() {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        key: const Key('searchField'),
        controller: _controller,
        focusNode: _focus,
        onChanged: _onChanged,
        onSubmitted: _search,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search phones, laptops, beauty…',
          prefixIcon: Icon(Icons.search_rounded, color: palette.muted),
          suffixIcon: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _controller.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _clear,
                  ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _chips() {
    Widget chip(String label, ShopCategory? category) {
      final selected = _category == category;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => setState(() => _category = category),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? context.palette.onBrand : context.palette.text,
          ),
        ),
      );
    }

    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        children: [
          chip('All', null),
          for (final category in shopCategories) chip(category.name, category),
        ],
      ),
    );
  }

  List<Widget> _content(ProductsProvider products) {
    // 1. Live search request.
    if (_query.isNotEmpty && _searching) {
      return [
        const SliverToBoxAdapter(child: LoadingBanner(text: 'Searching…')),
        const LoadingGrid(count: 4),
      ];
    }
    if (_query.isNotEmpty && _searchError != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(
            message: _searchError!,
            onRetry: () => _search(_query),
          ),
        ),
      ];
    }

    // 2. Browsing the catalog (no query) still needs the catalog loaded.
    if (_query.isEmpty && products.status == LoadStatus.loading) {
      return [
        const SliverToBoxAdapter(child: LoadingBanner()),
        const LoadingGrid(),
      ];
    }
    if (_query.isEmpty && products.status == LoadStatus.error) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(
            message: products.error ?? 'Could not load products.',
            onRetry: () => context.read<ProductsProvider>().load(),
          ),
        ),
      ];
    }

    final visible = _visible(products.products);
    if (visible.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.search_off_rounded,
            tint: Tints.lavender,
            title: 'No matches',
            message: _query.isEmpty
                ? 'Nothing in this category yet.'
                : 'We found nothing for “$_query”. Try another word.',
            actionLabel: 'Clear filters',
            onAction: () {
              _clear();
              setState(() => _category = null);
            },
          ),
        ),
      ];
    }

    return [
      _toolbar(visible.length),
      ProductGrid(products: visible, heroPrefix: 'explore'),
    ];
  }

  /// "24 results            Most popular ▾"
  Widget _toolbar(int? count) {
    final palette = context.palette;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                count == null ? 'Searching…' : '$count products',
                style: TextStyle(color: palette.muted, fontSize: 14),
              ),
            ),
            PopupMenuButton<SortOrder>(
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              color: palette.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              itemBuilder: (context) => [
                for (final order in SortOrder.values)
                  PopupMenuItem(value: order, child: Text(order.label)),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swap_vert_rounded,
                      size: 18,
                      color: palette.text,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _sort.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
