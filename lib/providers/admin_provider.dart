import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';
import '../models/order.dart';
import '../models/employee.dart';
import '../services/api_service.dart';

class AdminProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  String _adminEmail = '';
  bool _useApi = true; // Toggle to use API or local storage

  // Sample data
  List<Product> _products = [];
  List<Order> _orders = [];
  List<Employee> _employees = [];

  bool get isLoggedIn => _isLoggedIn;
  String get adminEmail => _adminEmail;
  List<Product> get products => _products;
  List<Order> get orders => _orders;
  List<Employee> get employees => _employees;
  bool get useApi => _useApi;

  // Initialize and load data from storage
  Future<void> initialize() async {
    await checkAdminLoginStatus();
    await loadProducts();
    await loadOrders();
    await loadEmployees();
  }

  // Check admin login status
  Future<void> checkAdminLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('admin_logged_in') ?? false;
    _adminEmail = prefs.getString('admin_email') ?? '';
    notifyListeners();
  }

  // Admin Login
  Future<bool> login(String email, String password) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Simple validation (in production, this should be done via API)
    if (email == 'admin@glowiva.com' && password == 'admin123') {
      _isLoggedIn = true;
      _adminEmail = email;

      // Save admin login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('admin_logged_in', true);
      await prefs.setString('admin_email', email);

      // Reload data after login to ensure fresh data
      await loadProducts();
      await loadOrders();
      await loadEmployees();

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _adminEmail = '';

    // Only clear admin login state, keep products/orders/employees data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_logged_in');
    await prefs.remove('admin_email');

    notifyListeners();
  }

  // Products Management
  Future<void> loadProducts() async {
    if (_useApi) {
      try {
        // Try loading from API first
        _products = await ApiService.getProducts();
        notifyListeners();
        return;
      } catch (e) {
        // API failed, falling back to local storage
        _useApi = false; // Disable API for this session
      }
    }

    // Fallback to local storage
    final prefs = await SharedPreferences.getInstance();
    final productsJson = prefs.getString('products');

    if (productsJson != null) {
      final List<dynamic> decoded = json.decode(productsJson);
      _products = decoded.map((json) => Product.fromJson(json)).toList();
      notifyListeners();
      return;
    }

    // Check if this is first run (no data at all)
    final hasRunBefore = prefs.getBool('has_run_before') ?? false;
    if (hasRunBefore) {
      // If has run before but no data, keep it empty
      _products = [];
      notifyListeners();
      return;
    }

    // Mark that app has run before
    await prefs.setBool('has_run_before', true);

    // Default data if no saved data exists
    _products = [
      Product(
        id: '1',
        name: 'Vaseline gluta hya',
        sku: 'PRD7800384495894KH8',
        category: 'Lotion',
        cost: 610,
        price: 900,
        sellingPrice: 900,
        stock: 2,
        imageUrl: '',
      ),
      Product(
        id: '2',
        name: 'HANDAIYAN Vegan Lip Cheeks - Lip Gloss',
        sku: 'PRD7800343928AWVC9',
        category: 'Other',
        cost: 190,
        price: 280,
        sellingPrice: 280,
        stock: 1,
        imageUrl: '',
      ),
      Product(
        id: '3',
        name: 'Beauty Glazed Ultra Matte Mini Liquid Lipstick',
        sku: 'PRD7800330362SZFEXF',
        category: 'Other',
        cost: 75,
        price: 100,
        sellingPrice: 100,
        stock: 10,
        imageUrl: '',
      ),
      Product(
        id: '4',
        name: 'Swiss Beauty Pure Matte Creamy Lipstick',
        sku: 'PRD7800339672R4FK365',
        category: 'Other',
        cost: 230,
        price: 380,
        sellingPrice: 380,
        stock: 1,
        imageUrl: '',
      ),
      Product(
        id: '5',
        name: 'Beauty Glazed Velvet Liquid Blush',
        sku: 'PRD7800333850975M50',
        category: 'Other',
        cost: 190,
        price: 280,
        sellingPrice: 280,
        stock: 4,
        imageUrl: '',
      ),
      Product(
        id: '6',
        name: 'Beauty Glazed Lip Oil',
        sku: 'PRD78003229948DsLJM',
        category: 'Other',
        cost: 140,
        price: 250,
        sellingPrice: 250,
        stock: 7,
        imageUrl: '',
      ),
      Product(
        id: '7',
        name: 'Beauty Glazed - Give Me Mocha',
        sku: 'PRD78003227940CSDN',
        category: 'Other',
        cost: 360,
        price: 550,
        sellingPrice: 550,
        stock: 6,
        imageUrl: '',
      ),
      Product(
        id: '8',
        name: 'Heng Fang Dream Matte 6pcs Lipstick Set',
        sku: 'PRD78003188442982RM',
        category: 'Other',
        cost: 340,
        price: 600,
        sellingPrice: 600,
        stock: 1,
        imageUrl: '',
      ),
      Product(
        id: '9',
        name: 'Sasi Powder BB - 50g',
        sku: 'PRD78004794807775A',
        category: 'Other',
        cost: 220,
        price: 350,
        sellingPrice: 350,
        stock: 9,
        imageUrl: '',
      ),
    ];
    await _saveProducts();
    notifyListeners();
  }

  Future<void> _saveProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = json.encode(_products.map((p) => p.toJson()).toList());
    await prefs.setString('products', productsJson);
  }

  Future<void> addProduct(Product product) async {
    if (_useApi) {
      try {
        final created = await ApiService.createProduct(product);
        _products.insert(0, created);
        notifyListeners();
        return;
      } catch (e) {
        // API failed, falling back to local storage
        _useApi = false;
      }
    }

    // Fallback to local storage
    _products.add(product);
    await _saveProducts();
    notifyListeners();
  }

  Future<void> updateProduct(Product product) async {
    if (_useApi && product.id != null) {
      try {
        final updated = await ApiService.updateProduct(product.id!, product);
        final index = _products.indexWhere((p) => p.id == product.id);
        if (index != -1) {
          _products[index] = updated;
          notifyListeners();
        }
        return;
      } catch (e) {
        // API failed, falling back to local storage
        _useApi = false;
      }
    }

    // Fallback to local storage
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      await _saveProducts();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId) async {
    if (_useApi) {
      try {
        await ApiService.deleteProduct(productId);
        _products.removeWhere((p) => p.id == productId);
        notifyListeners();
        return;
      } catch (e) {
        // API failed, falling back to local storage
        _useApi = false;
      }
    }

    // Fallback to local storage
    _products.removeWhere((p) => p.id == productId);
    await _saveProducts();
    notifyListeners();
  }

  // Orders Management
  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString('orders');

    if (ordersJson != null) {
      final List<dynamic> decoded = json.decode(ordersJson);
      _orders = decoded.map((json) => Order.fromJson(json)).toList();
      notifyListeners();
      return;
    }

    // Check if this is first run (no data at all)
    final hasRunBefore = prefs.getBool('has_run_before') ?? false;
    if (hasRunBefore) {
      // If has run before but no data, keep it empty
      _orders = [];
      notifyListeners();
      return;
    }

    // Default data if no saved data exists
    _orders = [
      Order(
        id: '1',
        userId: 'user1',
        orderNumber: 'GLWT76622539464000038',
        customerName: 'Halima',
        items: [],
        totalAmount: 1300.00,
        profit: 630.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 20),
        createdAt: DateTime(2025, 12, 20),
        status: 'Completed',
      ),
      Order(
        id: '2',
        userId: 'user2',
        orderNumber: 'GLWT76622535587200035',
        customerName: 'Maksuda aktar',
        items: [],
        totalAmount: 850.00,
        profit: 450.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 20),
        createdAt: DateTime(2025, 12, 20),
        status: 'Completed',
      ),
      Order(
        id: '3',
        userId: 'user3',
        orderNumber: 'GLWT76622532086000034',
        customerName: 'Monisha',
        items: [],
        totalAmount: 900.00,
        profit: 500.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 20),
        createdAt: DateTime(2025, 12, 20),
        status: 'Completed',
      ),
      Order(
        id: '4',
        userId: 'user4',
        orderNumber: 'GLWT76590170050700033',
        customerName: 'Fatima',
        items: [],
        totalAmount: 360.00,
        profit: 130.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 16),
        createdAt: DateTime(2025, 12, 16),
        status: 'Completed',
      ),
      Order(
        id: '5',
        userId: 'user5',
        orderNumber: 'GLWT76500367128200032',
        customerName: 'Farjana',
        items: [],
        totalAmount: 850.00,
        profit: 450.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 6),
        createdAt: DateTime(2025, 12, 6),
        status: 'Completed',
      ),
      Order(
        id: '6',
        userId: 'user6',
        orderNumber: 'GLWT76499816543500031',
        customerName: 'Nahid Uddin',
        items: [],
        totalAmount: 850.00,
        profit: 450.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 6),
        createdAt: DateTime(2025, 12, 6),
        status: 'Completed',
      ),
      Order(
        id: '7',
        userId: 'user7',
        orderNumber: 'GLWT76482880551700030',
        customerName: 'Monisha',
        items: [],
        totalAmount: 900.00,
        profit: 500.00,
        employeeName: 'Namira Kabir',
        commission: 30,
        orderDate: DateTime(2025, 12, 4),
        createdAt: DateTime(2025, 12, 4),
        status: 'Completed',
      ),
    ];
    await _saveOrders();
    notifyListeners();
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = json.encode(_orders.map((o) => o.toJson()).toList());
    await prefs.setString('orders', ordersJson);
  }

  Future<void> addOrder(Order order) async {
    _orders.add(order);
    await _saveOrders();

    // Also add to user's order list
    final prefs = await SharedPreferences.getInstance();
    final userOrdersJson = prefs.getString('user_orders_${order.userId}');
    List<dynamic> userOrders = [];
    if (userOrdersJson != null) {
      userOrders = json.decode(userOrdersJson);
    }
    userOrders.insert(0, order.toJson());
    await prefs.setString(
        'user_orders_${order.userId}', json.encode(userOrders));

    notifyListeners();
  }

  Future<void> deleteOrder(String orderId) async {
    final order = _orders.firstWhere((o) => o.id == orderId);
    _orders.removeWhere((o) => o.id == orderId);
    await _saveOrders();

    // Also remove from user's order list
    final prefs = await SharedPreferences.getInstance();
    final userOrdersJson = prefs.getString('user_orders_${order.userId}');
    if (userOrdersJson != null) {
      List<dynamic> userOrders = json.decode(userOrdersJson);
      userOrders.removeWhere((o) => o['id'] == orderId);
      await prefs.setString(
          'user_orders_${order.userId}', json.encode(userOrders));
    }

    notifyListeners();
  }

  // Employees Management
  Future<void> loadEmployees() async {
    final prefs = await SharedPreferences.getInstance();
    final employeesJson = prefs.getString('employees');

    if (employeesJson != null && employeesJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(employeesJson);
        _employees = decoded.map((json) => Employee.fromJson(json)).toList();
        notifyListeners();
        return;
      } catch (e) {
        // Error loading employees, will initialize with defaults if needed
      }
    }

    // Only initialize with default data if this is truly the first run
    final hasRunBefore = prefs.getBool('has_run_before') ?? false;
    if (!hasRunBefore) {
      // First time setup - create default employees
      _employees = [
        Employee(
          id: '1',
          name: 'Namira Kabir',
          phoneNumber: '01765945007',
          position: 'Sales Associate',
          commissionPerOrder: 30,
          hireDate: DateTime(2025, 10, 29),
        ),
        Employee(
          id: '2',
          name: 'Sumaiya Bushra',
          phoneNumber: '01827320081',
          position: 'Sales Associate',
          commissionPerOrder: 25,
          hireDate: DateTime(2025, 10, 23),
        ),
        Employee(
          id: '3',
          name: 'Fahima Akter',
          phoneNumber: '01837647776',
          position: 'Sales Associate',
          commissionPerOrder: 30,
          hireDate: DateTime(2025, 10, 23),
        ),
        Employee(
          id: '4',
          name: 'Tanvir Hossain',
          phoneNumber: '01826083575',
          position: 'Manager',
          commissionPerOrder: 4,
          hireDate: DateTime(2025, 10, 22),
        ),
        Employee(
          id: '5',
          name: 'naim hasan',
          phoneNumber: '01765445884',
          position: 'Admin',
          commissionPerOrder: 0,
          hireDate: DateTime(2025, 10, 22),
        ),
        Employee(
          id: '6',
          name: 'Saima Akther',
          phoneNumber: '01323727772',
          position: 'Admin',
          commissionPerOrder: 0,
          hireDate: DateTime(2025, 10, 22),
        ),
        Employee(
          id: '7',
          name: 'Muhtasim Mahin',
          phoneNumber: '01314893085',
          position: 'Admin',
          commissionPerOrder: 0,
          hireDate: DateTime(2025, 10, 22),
        ),
      ];
      await _saveEmployees();
      notifyListeners();
    } else {
      // Has run before but no employee data - start with empty list
      _employees = [];
      notifyListeners();
    }
  }

  Future<void> _saveEmployees() async {
    final prefs = await SharedPreferences.getInstance();
    final employeesJson =
        json.encode(_employees.map((e) => e.toJson()).toList());
    await prefs.setString('employees', employeesJson);
  }

  Future<void> addEmployee(Employee employee) async {
    _employees.add(employee);
    await _saveEmployees();
    notifyListeners();
  }

  Future<void> updateEmployee(Employee employee) async {
    final index = _employees.indexWhere((e) => e.id == employee.id);
    if (index != -1) {
      _employees[index] = employee;
      await _saveEmployees();
      notifyListeners();
    }
  }

  Future<void> deleteEmployee(String employeeId) async {
    _employees.removeWhere((e) => e.id == employeeId);
    await _saveEmployees();
    notifyListeners();
  }

  // Clear all admin data and reset to defaults
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();

    // Clear in-memory data
    _products.clear();
    _orders.clear();
    _employees.clear();

    // Save empty arrays to SharedPreferences to prevent reloading defaults
    await prefs.setString('products', json.encode([]));
    await prefs.setString('orders', json.encode([]));
    await prefs.setString('employees', json.encode([]));

    notifyListeners();
  }

  // Reset to default data
  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();

    // Remove existing data to trigger default data creation
    await prefs.remove('products');
    await prefs.remove('orders');
    await prefs.remove('employees');
    await prefs.remove('has_run_before');

    // Reload with default data
    await loadProducts();
    await loadOrders();
    await loadEmployees();

    notifyListeners();
  }
}
