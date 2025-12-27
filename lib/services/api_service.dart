import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import '../models/product.dart';

class ApiService {
  // Products
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConfig.products))
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      }
      throw Exception('Failed to load products: ${response.statusCode}');
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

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
      }
      throw Exception('Failed to create product: ${response.statusCode}');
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
