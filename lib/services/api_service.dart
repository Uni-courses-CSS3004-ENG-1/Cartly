import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/product.dart';

/// Talks to the DummyJSON REST API. Every method throws an [ApiException]
/// with a short, human message when something goes wrong.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static const baseUrl = 'https://dummyjson.com';
  static const _timeout = Duration(seconds: 12);

  final http.Client _client;

  /// All products Cartly sells (phones, laptops, beauty, home…).
  Future<List<Product>> fetchProducts() async {
    final json = await _get('/products?limit=0');
    return _parseList(json)
        .where((product) => storeSlugs.contains(product.category))
        .toList();
  }

  /// Live search, used by the Explore tab.
  Future<List<Product>> searchProducts(String query) async {
    final q = Uri.encodeQueryComponent(query.trim());
    final json = await _get('/products/search?q=$q&limit=0');
    return _parseList(json)
        .where((product) => storeSlugs.contains(product.category))
        .toList();
  }

  /// One product, used when a deep link opens a product we have not loaded.
  Future<Product> fetchProduct(int id) async {
    final json = await _get('/products/$id');
    return Product.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl$path'))
          .timeout(_timeout);

      if (response.statusCode == 404) {
        throw const ApiException('We could not find that product.');
      }
      if (response.statusCode != 200) {
        throw ApiException(
          'The store is not answering (${response.statusCode}).',
        );
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } catch (_) {
      // SocketException, TimeoutException, bad JSON…
      throw const ApiException('No internet connection.');
    }
  }

  List<Product> _parseList(Map<String, dynamic> json) {
    final list = json['products'] as List;
    return list
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
