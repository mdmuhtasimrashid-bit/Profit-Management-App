import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/order.dart';

class ProfileProvider with ChangeNotifier {
  List<Order> _recentOrders = [];
  bool _isLoading = false;

  List<Order> get recentOrders => _recentOrders;
  bool get isLoading => _isLoading;

  Future<void> fetchRecentOrders(String userId) async {
    _isLoading = true;
    notifyListeners();

    // Load user's orders from storage
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = prefs.getString('user_orders_$userId');

      if (ordersJson != null) {
        final List<dynamic> decoded = json.decode(ordersJson);
        _recentOrders = decoded.map((json) => Order.fromJson(json)).toList();
        // Sort by date, most recent first
        _recentOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        _recentOrders = [];
      }
    } catch (e) {
      // Error loading orders
      _recentOrders = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updatePerformance(User user) async {
    // This would typically sync with backend
    notifyListeners();
  }
}
