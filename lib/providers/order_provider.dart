import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/order.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders(String userId) async {
    _isLoading = true;
    notifyListeners();

    // Load from storage
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString('user_orders_$userId');

    if (ordersJson != null) {
      final List<dynamic> decoded = json.decode(ordersJson);
      _orders = decoded.map((json) => Order.fromJson(json)).toList();
    } else {
      _orders = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createOrder(Order order) async {
    _isLoading = true;
    notifyListeners();

    try {
      _orders.insert(0, order);

      // Save to user's orders
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = json.encode(_orders.map((o) => o.toJson()).toList());
      await prefs.setString('user_orders_${order.userId}', ordersJson);

      // Also save to admin's orders list
      final adminOrdersJson = prefs.getString('orders');
      List<dynamic> adminOrders = [];
      if (adminOrdersJson != null) {
        adminOrders = json.decode(adminOrdersJson);
      }
      adminOrders.insert(0, order.toJson());
      await prefs.setString('orders', json.encode(adminOrders));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteOrder(String orderId) async {
    final order = _orders.firstWhere((o) => o.id == orderId);
    _orders.removeWhere((order) => order.id == orderId);

    // Save to storage
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = json.encode(_orders.map((o) => o.toJson()).toList());
    await prefs.setString('user_orders_${order.userId}', ordersJson);

    notifyListeners();
  }
}
