class Product {
  final String? id; // MongoDB _id (nullable for new products)
  final String name;
  final String sku;
  final String category;
  final double sellingPrice;
  final double cost;
  final double price;
  final int stock;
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
