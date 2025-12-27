import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import '../models/order.dart';

class CreateOrderPage extends StatefulWidget {
  const CreateOrderPage({super.key});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final Map<String, int> _selectedProducts = {};
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
      Provider.of<AdminProvider>(context, listen: false).loadEmployees();
    });
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    super.dispose();
  }

  double _calculateTotal() {
    double total = 0;
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);

    _selectedProducts.forEach((productId, quantity) {
      final product = productProvider.products.firstWhere(
        (p) => p.id == productId,
      );
      total += product.sellingPrice * quantity;
    });

    return total;
  }

  Future<void> _createOrder() async {
    if (_selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one product'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);

    final items = _selectedProducts.entries.map((entry) {
      final product = productProvider.products.firstWhere(
        (p) => p.id == entry.key,
      );
      return OrderItem(
        productId: product.id ?? '',
        productName: product.name,
        quantity: entry.value,
        price: product.sellingPrice,
      );
    }).toList();

    final user = authProvider.user!;
    final employeeName = '${user.firstName} ${user.lastName}';
    final totalAmount = _calculateTotal();

    // Calculate profit (selling price - cost) for all items
    double totalProfit = 0;
    for (var entry in _selectedProducts.entries) {
      final product = productProvider.products.firstWhere(
        (p) => p.id == entry.key,
      );
      final itemProfit = (product.sellingPrice - product.cost) * entry.value;
      totalProfit += itemProfit;
    }

    // Get employee commission rate
    final employee = adminProvider.employees.firstWhere(
      (e) => e.id == user.id,
      orElse: () => adminProvider.employees.firstWhere(
        (e) => e.email == user.email,
        orElse: () => adminProvider.employees.first,
      ),
    );
    final commissionAmount = employee.commissionPerOrder.toInt();

    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.id,
      items: items,
      totalAmount: totalAmount,
      status: 'Pending',
      createdAt: DateTime.now(),
      customerName: _customerNameController.text.isEmpty
          ? null
          : _customerNameController.text,
      customerPhone: _customerPhoneController.text.isEmpty
          ? null
          : _customerPhoneController.text,
      employeeName: employeeName,
      orderDate: DateTime.now(),
      profit: totalProfit,
      commission: commissionAmount,
    );

    final success = await orderProvider.createOrder(order);

    if (success) {
      // Update user performance metrics
      await authProvider.updatePerformanceAfterOrder(
        ordersCreated: user.ordersCreated + 1,
        totalRevenue: user.totalRevenue + totalAmount,
        commissionAmount: commissionAmount.toDouble(),
      );
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order created successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Order'),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          if (productProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Customer Information (Optional)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _customerNameController,
                      decoration: InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _customerPhoneController,
                      decoration: InputDecoration(
                        labelText: 'Customer Phone',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Select Products',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...productProvider.products.map((product) {
                      final quantity = _selectedProducts[product.id] ?? 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            '৳${product.sellingPrice} • Stock: ${product.stock}',
                          ),
                          trailing: SizedBox(
                            width: 120,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: quantity > 0
                                      ? () {
                                          setState(() {
                                            final key = product.id ?? '';
                                            if (quantity == 1) {
                                              _selectedProducts.remove(key);
                                            } else {
                                              _selectedProducts[key] =
                                                  quantity - 1;
                                            }
                                          });
                                        }
                                      : null,
                                  color: const Color(0xFF14B8A6),
                                ),
                                Text(
                                  quantity.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: quantity < product.stock
                                      ? () {
                                          setState(() {
                                            _selectedProducts[product.id ??
                                                ''] = quantity + 1;
                                          });
                                        }
                                      : null,
                                  color: const Color(0xFF14B8A6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '৳${_calculateTotal().toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14B8A6),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: _createOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF14B8A6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Create Order',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
