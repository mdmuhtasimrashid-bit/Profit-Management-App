/// Product model representing an item in the inventory
/// 
/// Contains all essential product information including pricing,
/// inventory levels, and identification details.
class Product {
  /// Unique identifier (MongoDB ObjectId or local UUID)
  final String? id;
  
  /// Display name of the product
  final String name;
  
  /// Stock Keeping Unit - unique identifier for inventory
  final String sku;
  
  /// Product category for organization and filtering
  final String category;
  
  /// Price at which the product is sold to customers
  final double sellingPrice;
  
  /// Cost price of the product (for profit calculation)
  final double cost;
  
  /// Retail price (same as sellingPrice, kept for compatibility)
  final double price;
  
  /// Current stock level
  final int stock;
  
  /// URL or base64 encoded image of the product
  final String imageUrl;

  Product({
    this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.sellingPrice,
    this.cost = 0,
    this.price = 0,
    required this.stock,
    required this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle both MongoDB _id and local id
    final productId = json['_id'] ?? json['id'] ?? '';

    return Product(
      id: productId is Map ? productId['\$oid'] : productId.toString(),
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      category: json['category'] ?? '',
      sellingPrice: (json['sellingPrice'] ?? json['price'] ?? 0).toDouble(),
      cost: (json['cost'] ?? 0).toDouble(),
      price: (json['price'] ?? json['sellingPrice'] ?? 0).toDouble(),
      stock: json['stock'] is int
          ? json['stock']
          : int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'name': name,
      'sku': sku,
      'category': category,
      'sellingPrice': sellingPrice,
      'cost': cost,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
    };

    // Only include id if it exists (for updates)
    if (id != null && id!.isNotEmpty) {
      data['_id'] = id!;
    }

    return data;
  }

  bool get inStock => stock > 0;
}
