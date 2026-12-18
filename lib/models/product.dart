/// One product from the DummyJSON REST API (https://dummyjson.com/products).
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    this.warranty = '',
    this.shipping = '',
    this.returnPolicy = '',
    this.reviews = const [],
  });

  final int id;
  final String title;
  final String description;
  final String category; // API slug, e.g. "smartphones"
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String thumbnail;
  final List<String> images;
  final String warranty;
  final String shipping;
  final String returnPolicy;
  final List<Review> reviews;

  /// The API can send `9.99` or `10`. `as num` accepts both,
  /// then `.toDouble()` makes it a double, so an int never crashes the app.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      stock: json['stock'] as int? ?? 0,
      brand: json['brand'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: List<String>.from(json['images'] as List? ?? const []),
      warranty: json['warrantyInformation'] as String? ?? '',
      shipping: json['shippingInformation'] as String? ?? '',
      returnPolicy: json['returnPolicy'] as String? ?? '',
      reviews: (json['reviews'] as List? ?? const [])
          .map((review) => Review.fromJson(review as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Same keys as the API, so a cached product goes back through [fromJson].
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'discountPercentage': discountPercentage,
    'rating': rating,
    'stock': stock,
    'brand': brand,
    'thumbnail': thumbnail,
    'images': images,
    'warrantyInformation': warranty,
    'shippingInformation': shipping,
    'returnPolicy': returnPolicy,
    'reviews': reviews.map((review) => review.toJson()).toList(),
  };

  int get discount => discountPercentage.round();

  /// Price before the discount, e.g. 1,208.78 for 1,099.99 at -9%.
  double get oldPrice => price / (1 - discountPercentage / 100);

  bool get inStock => stock > 0;

  /// The first photo is the best one for cards and the deal banner.
  String get coverImage => images.isNotEmpty ? images.first : thumbnail;
}

class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    this.productId = 0,
  });

  final int rating;
  final String comment;
  final String reviewerName;

  /// Only set on reviews written in Cartly, so we know which product
  /// they belong to. API reviews are stored inside their product.
  final int productId;

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      rating: (json['rating'] as num? ?? 0).toInt(),
      comment: json['comment'] as String? ?? '',
      reviewerName: json['reviewerName'] as String? ?? '',
      productId: json['productId'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'rating': rating,
    'comment': comment,
    'reviewerName': reviewerName,
    'productId': productId,
  };
}
