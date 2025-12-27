import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String _selectedCategory = 'All Categories';
  bool _showOnlyAvailable = false;

  List<Product> get products => _filteredProducts;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  bool get showOnlyAvailable => _showOnlyAvailable;

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    // Load from admin provider's storage instead
    final prefs = await SharedPreferences.getInstance();
    final productsJson = prefs.getString('products');

    if (productsJson != null) {
      final List<dynamic> decoded = json.decode(productsJson);
      _products = decoded.map((json) => Product.fromJson(json)).toList();
    } else {
      // Default mock data if no saved data
      _products = [];
    }

    _filteredProducts = List.from(_products);
    _isLoading = false;
    notifyListeners();
  }

  void filterProducts(String searchQuery) {
    if (searchQuery.isEmpty) {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products
          .where((product) =>
              product.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              product.sku.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    _applyFilters();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setShowOnlyAvailable(bool value) {
    _showOnlyAvailable = value;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredProducts = List.from(_products);

    if (_selectedCategory != 'All Categories') {
      _filteredProducts = _filteredProducts
          .where((product) => product.category == _selectedCategory)
          .toList();
    }

    if (_showOnlyAvailable) {
      _filteredProducts =
          _filteredProducts.where((product) => product.inStock).toList();
    }

    notifyListeners();
  }

  List<String> getCategories() {
    final categories = _products.map((p) => p.category).toSet().toList();
    categories.insert(0, 'All Categories');
    return categories;
  }
}
