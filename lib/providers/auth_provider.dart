import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isAuthenticated = false;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String email, String password) async {
    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));

    // Check against registered users
    final prefs = await SharedPreferences.getInstance();
    final users = prefs.getStringList('registered_users') ?? [];

    for (var userStr in users) {
      final userData = json.decode(userStr);
      if (userData['email'] == email && userData['password'] == password) {
        _user = User(
          id: userData['id'],
          email: userData['email'],
          firstName: userData['firstName'],
          lastName: userData['lastName'],
          phoneNumber: userData['phoneNumber'],
          commissionEnabled: true,
          ordersCreated: userData['ordersCreated'] ?? 0,
          totalRevenue: (userData['totalRevenue'] ?? 0).toDouble(),
          commissionEarned: (userData['commissionEarned'] ?? 0).toDouble(),
          commissionStatus: 'Active',
        );
        _isAuthenticated = true;

        // Save to shared preferences
        await prefs.setString('user_email', email);
        await prefs.setString('user_id', userData['id']);
        await prefs.setBool('is_authenticated', true);

        notifyListeners();
        return true;
      }
    }
    return false;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));

    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    _user = User(
      id: userId,
      email: email,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
    );
    _isAuthenticated = true;

    // Save to shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setBool('is_authenticated', true);

    // Save user credentials for login
    final users = prefs.getStringList('registered_users') ?? [];
    final userJson = json.encode({
      'id': userId,
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
    });
    users.add(userJson);
    await prefs.setStringList('registered_users', users);

    // Create employee record in admin system
    final employeesJson = prefs.getString('employees');
    List<dynamic> employees = [];
    if (employeesJson != null && employeesJson.isNotEmpty) {
      try {
        employees = json.decode(employeesJson);
      } catch (e) {
        // Error loading existing employees
        employees = [];
      }
    }

    // Check if employee already exists
    final existingIndex =
        employees.indexWhere((e) => e['id'] == userId || e['email'] == email);
    final employeeData = {
      'id': userId,
      'name': '$firstName $lastName',
      'phoneNumber': phoneNumber,
      'position': 'Sales Associate',
      'commissionPerOrder': 25.0,
      'hireDate': DateTime.now().toIso8601String(),
      'email': email,
    };

    if (existingIndex != -1) {
      // Update existing employee
      employees[existingIndex] = employeeData;
    } else {
      // Add new employee
      employees.add(employeeData);
    }

    await prefs.setString('employees', json.encode(employees));

    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _user = null;
    _isAuthenticated = false;

    final prefs = await SharedPreferences.getInstance();
    // Only remove user-specific auth data, not all data
    await prefs.remove('user_email');
    await prefs.remove('user_id');
    await prefs.remove('is_authenticated');

    notifyListeners();
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required bool commissionEnabled,
  }) async {
    if (_user != null) {
      _user = User(
        id: _user!.id,
        email: _user!.email,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        commissionEnabled: commissionEnabled,
        ordersCreated: _user!.ordersCreated,
        totalRevenue: _user!.totalRevenue,
        commissionEarned: _user!.commissionEarned,
        commissionStatus: _user!.commissionStatus,
      );

      // Update in storage
      final prefs = await SharedPreferences.getInstance();
      final users = prefs.getStringList('registered_users') ?? [];
      final updatedUsers = users.map((userStr) {
        final userData = json.decode(userStr);
        if (userData['id'] == _user!.id) {
          userData['firstName'] = firstName;
          userData['lastName'] = lastName;
          userData['phoneNumber'] = phoneNumber;
          userData['ordersCreated'] = _user!.ordersCreated;
          userData['totalRevenue'] = _user!.totalRevenue;
          userData['commissionEarned'] = _user!.commissionEarned;
        }
        return json.encode(userData);
      }).toList();
      await prefs.setStringList('registered_users', updatedUsers);

      notifyListeners();
    }
  }

  Future<void> updatePerformanceAfterOrder({
    required int ordersCreated,
    required double totalRevenue,
    double commissionAmount = 0,
  }) async {
    if (_user != null) {
      // Use the actual commission amount from the order
      final newCommission = commissionAmount;

      _user = User(
        id: _user!.id,
        email: _user!.email,
        firstName: _user!.firstName,
        lastName: _user!.lastName,
        phoneNumber: _user!.phoneNumber,
        commissionEnabled: _user!.commissionEnabled,
        ordersCreated: ordersCreated,
        totalRevenue: totalRevenue,
        commissionEarned: _user!.commissionEarned + newCommission,
        commissionStatus: _user!.commissionStatus,
      );

      // Update in storage
      final prefs = await SharedPreferences.getInstance();
      final users = prefs.getStringList('registered_users') ?? [];
      final updatedUsers = users.map((userStr) {
        final userData = json.decode(userStr);
        if (userData['id'] == _user!.id) {
          userData['ordersCreated'] = ordersCreated;
          userData['totalRevenue'] = totalRevenue;
          userData['commissionEarned'] = _user!.commissionEarned;
        }
        return json.encode(userData);
      }).toList();
      await prefs.setStringList('registered_users', updatedUsers);

      notifyListeners();
    }
  }

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    if (_isAuthenticated) {
      final email = prefs.getString('user_email') ?? '';
      final userId = prefs.getString('user_id') ?? '';

      // Load user from registered users
      final users = prefs.getStringList('registered_users') ?? [];
      for (var userStr in users) {
        final userData = json.decode(userStr);
        if (userData['email'] == email || userData['id'] == userId) {
          _user = User(
            id: userData['id'],
            email: userData['email'],
            firstName: userData['firstName'],
            lastName: userData['lastName'],
            phoneNumber: userData['phoneNumber'],
            commissionEnabled: userData['commissionEnabled'] ?? true,
            ordersCreated: userData['ordersCreated'] ?? 0,
            totalRevenue: (userData['totalRevenue'] ?? 0).toDouble(),
            commissionEarned: (userData['commissionEarned'] ?? 0).toDouble(),
            commissionStatus: userData['commissionStatus'] ?? 'Active',
          );
          break;
        }
      }
    }
    notifyListeners();
  }
}
