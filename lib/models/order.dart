class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final String? customerName;
  final String? customerPhone;

  // Admin-specific fields
  final String? orderNumber;
  final double? profit;
  final String? employeeName;
  final int? commission;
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
