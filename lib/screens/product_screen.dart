import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/added_to_cart.dart';
import '../widgets/icon_tile.dart';
import '../widgets/price_row.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/save_button.dart';
import '../widgets/state_views.dart';

/// Product details. Opened from a card, or from a deep link like
/// `narxoz://store/product/1`, when the product may not be loaded yet.
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.productId, this.heroTag});

  final int productId;
  final String? heroTag;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  Future<Product>? _request;

  @override
  void initState() {
    super.initState();
    final known = context.read<ProductsProvider>().byId(widget.productId);
    if (known == null) _fetch();
  }

  void _fetch() {
    setState(() {
      _request = context.read<ApiService>().fetchProduct(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final known = context.watch<ProductsProvider>().byId(widget.productId);
    if (known != null) {
      return _ProductView(product: known, heroTag: widget.heroTag);
    }

    return FutureBuilder<Product>(
      future: _request,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return _ProductView(product: snapshot.data!, heroTag: widget.heroTag);
        }
        return Scaffold(
          appBar: AppBar(),
          body: snapshot.hasError
              ? ErrorView(message: '${snapshot.error}', onRetry: _fetch)
              : const Center(child: CircularProgressIndicator.adaptive()),
        );
      },
    );
  }
}

class _ProductView extends StatefulWidget {
  const _ProductView({required this.product, this.heroTag});

  final Product product;
  final String? heroTag;

  @override
  State<_ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<_ProductView> {
  final _pages = PageController();
  int _page = 0;
  int _quantity = 1;

  Product get product => widget.product;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _addToCart() {
    context.read<CartProvider>().add(product, quantity: _quantity);
    showAddedToCart(context, product);
  }

  void _copyLink() {
    Clipboard.setData(
      ClipboardData(text: 'narxoz://store/product/${product.id}'),
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Link copied')));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final galleryHeight = (MediaQuery.sizeOf(context).height * 0.44).clamp(
      300.0,
      460.0,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.surface,
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _gallery(galleryHeight)),
                SliverToBoxAdapter(child: _details()),
              ],
            ),
            _topButtons(),
          ],
        ),
        bottomNavigationBar: _buyBar(),
      ),
    );
  }

  /// Swipeable photos (PageView) with dots. The first photo flies in
  /// from the product card with a Hero animation.
  Widget _gallery(double height) {
    final palette = context.palette;
    final images = product.images.isEmpty
        ? [product.thumbnail]
        : product.images;
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      height: height + topInset,
      color: palette.plinth,
      padding: EdgeInsets.only(top: topInset + 44),
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: images.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final image = ProductImage(
                  url: images[index],
                  radius: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                );
                if (index != 0) return image;
                return Hero(
                  tag: widget.heroTag ?? 'product-${product.id}',
                  child: image,
                );
              },
            ),
          ),
          SizedBox(
            height: 40,
            child: images.length < 2
                ? null
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < images.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _page ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: i == _page ? palette.text : palette.line,
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _topButtons() {
    final palette = context.palette;

    Widget round(IconData icon, String label, VoidCallback onTap) {
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: palette.text),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Row(
          children: [
            round(Icons.arrow_back_ios_new_rounded, 'Back', () {
              context.canPop() ? context.pop() : context.go('/');
            }),
            const Spacer(),
            round(Icons.link_rounded, 'Copy link', _copyLink),
            const SizedBox(width: 10),
            SaveButton(product: product, size: 40),
          ],
        ),
      ),
    );
  }

  Widget _details() {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final caption = [
      if (product.brand.isNotEmpty) product.brand,
      categoryName(product.category),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: TextStyle(color: palette.muted, fontSize: 15)),
          const SizedBox(height: 6),
          Text(product.title, style: textTheme.headlineSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingLabel(
                rating: product.rating,
                reviews: product.reviews.length,
              ),
              _StockLabel(stock: product.stock),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: PriceRow(product: product, large: true)),
              if (product.discount >= 1)
                DiscountChip(percent: product.discount, large: true),
            ],
          ),
          const SizedBox(height: 18),
          _InfoPills(product: product),
          const SizedBox(height: 26),
          Text('About', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: textTheme.bodyLarge?.copyWith(color: palette.muted),
          ),
          if (product.reviews.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text('Reviews', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final review in product.reviews) _ReviewCard(review: review),
          ],
        ],
      ),
    );
  }

  Widget _buyBar() {
    final palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              QuantityStepper(
                value: _quantity,
                max: product.stock.clamp(1, 99),
                onChanged: (value) => setState(() => _quantity = value),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('addToCart'),
                  onPressed: product.inStock ? _addToCart : null,
                  child: FittedBox(
                    child: Text(
                      product.inStock
                          ? 'Add to cart · ${money(product.price * _quantity)}'
                          : 'Out of stock',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockLabel extends StatelessWidget {
  const _StockLabel({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final inStock = stock > 0;
    final text = !inStock
        ? 'Out of stock'
        : stock < 10
        ? 'Only $stock left'
        : 'In stock';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: inStock ? AppColors.success : AppColors.sale,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(fontSize: 13, color: context.palette.muted),
        ),
      ],
    );
  }
}

/// Shipping, warranty and returns — straight from the API.
class _InfoPills extends StatelessWidget {
  const _InfoPills({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = [
      if (product.shipping.isNotEmpty)
        (Icons.local_shipping_rounded, Tints.sage, product.shipping),
      if (product.warranty.isNotEmpty)
        (Icons.verified_user_rounded, Tints.sky, product.warranty),
      if (product.returnPolicy.isNotEmpty)
        (Icons.assignment_return_rounded, Tints.peach, product.returnPolicy),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (icon, tint, label) in items)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
            decoration: BoxDecoration(
              color: palette.canvas,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconTile(icon: icon, tint: tint, size: 28),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(label, style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.tile),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (var i = 0; i < 5; i++)
                Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: i < review.rating ? AppColors.star : palette.line,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(review.comment, style: TextStyle(color: palette.muted)),
        ],
      ),
    );
  }
}
