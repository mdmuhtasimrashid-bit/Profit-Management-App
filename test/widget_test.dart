import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordinary_glow/main.dart';
import 'package:ordinary_glow/models/product.dart';
import 'package:ordinary_glow/models/order.dart';
import 'package:ordinary_glow/models/user.dart';

void main() {
  testWidgets('App initializes correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that app loads without errors
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  group('Model Tests', () {
    test('Product model serialization', () {
      final product = Product(
        id: '1',
        name: 'Test Product',
        sku: 'TEST-001',
        category: 'Skincare',
        cost: 100,
        price: 200,
        sellingPrice: 200,
        stock: 10,
        imageUrl: '',
      );

      final json = product.toJson();
      final decoded = Product.fromJson(json);

      expect(decoded.name, equals('Test Product'));
      expect(decoded.sku, equals('TEST-001'));
      expect(decoded.stock, equals(10));
    });

    test('Order model creation', () {
      final order = Order(
        id: '1',
        userId: 'user1',
        orderNumber: 'ORD-001',
        items: [],
        totalAmount: 1000,
        status: 'Pending',
        createdAt: DateTime.now(),
      );

      expect(order.orderNumber, equals('ORD-001'));
      expect(order.status, equals('Pending'));
    });

    test('User model creation', () {
      final user = User(
        id: '1',
        email: 'test@example.com',
        firstName: 'John',
        lastName: 'Doe',
        phoneNumber: '1234567890',
      );

      expect(user.email, equals('test@example.com'));
      expect(user.firstName, equals('John'));
    });
  });
}

