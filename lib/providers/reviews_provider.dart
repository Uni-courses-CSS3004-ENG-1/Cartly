import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Reviews the user wrote in Cartly. Saved to disk, so they stay
/// after the app is killed and reopened.
class ReviewsProvider extends ChangeNotifier {
  ReviewsProvider(this._storage) : _reviews = _storage.loadMyReviews();

  final StorageService _storage;
  final List<Review> _reviews;

  List<Review> forProduct(int productId) =>
      _reviews.where((review) => review.productId == productId).toList();

  void add(Review review) {
    _reviews.insert(0, review); // newest first
    notifyListeners();
    _storage.saveMyReviews(_reviews);
  }
}
