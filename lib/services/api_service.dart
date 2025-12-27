import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/product.dart';

/// Service class for handling all API communications
/// Provides robust error handling and timeout management
class ApiService {
  // Products
  /// Fetches all products from the API
  /// Throws [Exception] if the request fails or times out
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConfig.products))
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        throw Exception('Products not found');
      } else if (response.statusCode == 500) {
        throw Exception('Server error. Please try again later');
      }
      throw Exception('Failed to load products: ${response.statusCode}');
    } on SocketException {
      throw Exception('No internet connection. Please check your network');
    } on http.ClientException {
      throw Exception('Failed to connect to server');
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  /// Creates a new product
  /// Returns the created [Product] with server-generated ID
  /// Throws [Exception] on network errors or server failures
  static Future<Product> createProduct(Product product) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.products),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(product.toJson()),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 201) {
        return Product.fromJson(json.decode(response.body));
      } else if (response.statusCode == 400) {
        throw Exception('Invalid product data');
      } else if (response.statusCode == 409) {
        throw Exception('Product with this SKU already exists');
      }
      throw Exception('Failed to create product: ${response.statusCode}');
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  static Future<Product> updateProduct(String id, Product product) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConfig.products}/$id'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(product.toJson()),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      }
      throw Exception('Failed to update product: ${response.statusCode}');
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  static Future<void> deleteProduct(String id) async {
    try {
      final response = await http
          .delete(Uri.parse('${ApiConfig.products}/$id'))
          .timeout(ApiConfig.timeout);

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
}
