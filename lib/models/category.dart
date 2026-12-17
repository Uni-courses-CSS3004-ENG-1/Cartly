import 'dart:ui' show Color;

/// A Cartly shelf. One shelf can hold several DummyJSON categories,
/// e.g. "Beauty" = beauty + skin-care + fragrances.
class ShopCategory {
  const ShopCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.slugs,
    required this.tint,
  });

  final String id;
  final String name;
  final String image; // 3D icon in assets/images/categories/
  final List<String> slugs;
  final Color tint; // pastel tile color behind the 3D icon

  bool contains(String apiCategory) => slugs.contains(apiCategory);
}

/// 12 shelves, 157 products from the API (cars and groceries are left out).
const shopCategories = [
  ShopCategory(
    id: 'phones',
    name: 'Phones',
    image: 'assets/images/categories/phones.png',
    tint: Color(0xFFE6DEF6),
    slugs: ['smartphones'],
  ),
  ShopCategory(
    id: 'computers',
    name: 'Laptops',
    image: 'assets/images/categories/computers.png',
    tint: Color(0xFFD3E6F3),
    slugs: ['laptops', 'tablets'],
  ),
  ShopCategory(
    id: 'audio',
    name: 'Audio',
    image: 'assets/images/categories/audio.png',
    tint: Color(0xFFDDE8D2),
    slugs: ['mobile-accessories'],
  ),
  ShopCategory(
    id: 'watches',
    name: 'Watches',
    image: 'assets/images/categories/watches.png',
    tint: Color(0xFFFCEBB5),
    slugs: ['mens-watches', 'womens-watches'],
  ),
  ShopCategory(
    id: 'beauty',
    name: 'Beauty',
    image: 'assets/images/categories/beauty.png',
    tint: Color(0xFFF9D9DC),
    slugs: ['beauty', 'fragrances', 'skin-care'],
  ),
  ShopCategory(
    id: 'fashion',
    name: 'Fashion',
    image: 'assets/images/categories/fashion.png',
    tint: Color(0xFFF1E3CC),
    slugs: ['mens-shirts', 'tops', 'womens-dresses'],
  ),
  ShopCategory(
    id: 'shoes',
    name: 'Shoes',
    image: 'assets/images/categories/shoes.png',
    tint: Color(0xFFD3EFE3),
    slugs: ['mens-shoes', 'womens-shoes'],
  ),
  ShopCategory(
    id: 'bags',
    name: 'Bags',
    image: 'assets/images/categories/bags.png',
    tint: Color(0xFFFFE1CF),
    slugs: ['womens-bags', 'womens-jewellery'],
  ),
  ShopCategory(
    id: 'sunglasses',
    name: 'Sunglasses',
    image: 'assets/images/categories/sunglasses.png',
    tint: Color(0xFFFFD9B8),
    slugs: ['sunglasses'],
  ),
  ShopCategory(
    id: 'sports',
    name: 'Sports',
    image: 'assets/images/categories/sports.png',
    tint: Color(0xFFDCE4F6),
    slugs: ['sports-accessories'],
  ),
  ShopCategory(
    id: 'home',
    name: 'Home',
    image: 'assets/images/categories/home.png',
    tint: Color(0xFFE4EFC4),
    slugs: ['furniture', 'home-decoration'],
  ),
  ShopCategory(
    id: 'kitchen',
    name: 'Kitchen',
    image: 'assets/images/categories/kitchen.png',
    tint: Color(0xFFF6D0C8),
    slugs: ['kitchen-accessories'],
  ),
];

/// Every API category that Cartly sells. Others (groceries, cars…) are hidden.
final Set<String> storeSlugs = {
  for (final category in shopCategories) ...category.slugs,
};

/// "smartphones" → "Phones", used for the small caption on product pages.
String categoryName(String apiCategory) {
  for (final category in shopCategories) {
    if (category.contains(apiCategory)) return category.name;
  }
  return apiCategory;
}

/// The Cartly shelf an API category belongs to.
ShopCategory? shelfOf(String apiCategory) {
  for (final category in shopCategories) {
    if (category.contains(apiCategory)) return category;
  }
  return null;
}

ShopCategory? categoryById(String id) {
  for (final category in shopCategories) {
    if (category.id == id) return category;
  }
  return null;
}
