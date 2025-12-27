/// Order model representing a customer purchase transaction
/// 
/// Contains order details, items, customer information, and
/// profit tracking for business analytics.
class Order {
  /// Unique order identifier
  final String id;
  
  /// ID of the user/employee who created the order
  final String userId;
  
  /// List of products included in this order
  final List<OrderItem> items;
  
  /// Total order amount (sum of all items)
  final double totalAmount;
  
  /// Current order status (pending, completed, cancelled)
  final String status;
  
  /// Timestamp when the order was created
  final DateTime createdAt;
  
  /// Customer's full name
  final String? customerName;
  
  /// Customer's contact phone number
  final String? customerPhone;

  // Admin-specific fields for reporting and analytics
  
  /// Human-readable order number (e.g., ORD-001)
  final String? orderNumber;
  
  /// Calculated profit (totalAmount - totalCost)
  final double? profit;
  
  /// Name of the employee who processed the order
  final String? employeeName;
  
  /// Commission earned by the employee on this order
  final int? commission;
  
  /// Date when the order was placed
  final DateTime? orderDate;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
    this.orderNumber,
    this.profit,
    this.employeeName,
    this.commission,
    this.orderDate,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      items: (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      status: json['status'] ?? 'Pending',
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      orderNumber: json['orderNumber'],
      profit:
          json['profit'] != null ? (json['profit'] as num).toDouble() : null,
      employeeName: json['employeeName'],
      commission: json['commission'],
      orderDate:
          json['orderDate'] != null ? DateTime.parse(json['orderDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'customerName': customerName,
      'customerPhone': customerPhone,
      'orderNumber': orderNumber,
      'profit': profit,
      'employeeName': employeeName,
      'commission': commission,
      'orderDate': orderDate?.toIso8601String(),
    };
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
    };
  }

  double get totalPrice => quantity * price;
}
