import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';
import 'admin_products_page.dart';
import 'admin_orders_page.dart';
import 'admin_employees_page.dart';
import 'admin_analytics_page.dart';
import 'admin_login_page.dart';
import 'database_viewer_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardContent(),
    const AdminProductsPage(),
    const AdminOrdersPage(),
    const AdminEmployeesPage(),
    const AdminAnalyticsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF14B8A6),
        elevation: 0,
        title: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = MediaQuery.of(context).size.width < 400;
            return Row(
              children: [
                Icon(Icons.spa, color: Colors.white, size: isNarrow ? 20 : 28),
                SizedBox(width: isNarrow ? 8 : 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ordinary Glow',
                        style: TextStyle(
                          fontSize: isNarrow ? 14 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'authentic skincare & makeup',
                        style: TextStyle(
                          fontSize: isNarrow ? 8 : 10,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DatabaseViewerPage(),
                ),
              );
            },
            icon: const Icon(Icons.storage),
            tooltip: 'Database Viewer',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Database Options',
            onSelected: (value) async {
              if (value == 'clear') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear All Data'),
                    content: const Text(
                      'This will remove all products, orders, and employees. You can start fresh with empty data. Continue?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await Provider.of<AdminProvider>(context, listen: false)
                      .clearAllData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'All data cleared! Starting fresh with empty database.'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                }
              } else if (value == 'reset') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset to Default Data'),
                    content: const Text(
                      'This will restore default products, orders, and employees. All your current data will be lost. Continue?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Reset to Defaults'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await Provider.of<AdminProvider>(context, listen: false)
                      .resetToDefaults();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Database reset to default values!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Clear All Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.refresh, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Reset to Defaults'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () async {
              await Provider.of<AdminProvider>(context, listen: false).logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AdminLoginPage()),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF14B8A6),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 10,
        unselectedFontSize: 9,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Employees',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, child) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final thisMonthStart = DateTime(now.year, now.month, 1);
        final thisYearStart = DateTime(now.year, 1, 1);

        // Calculate today's metrics
        final todayOrders = adminProvider.orders.where((o) {
          if (o.orderDate == null) return false;
          final orderDate =
              DateTime(o.orderDate!.year, o.orderDate!.month, o.orderDate!.day);
          return orderDate.isAtSameMomentAs(today);
        }).toList();
        final todayRevenue =
            todayOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
        final todayProfit =
            todayOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));

        // Calculate this month's metrics
        final monthOrders = adminProvider.orders
            .where((o) =>
                o.orderDate != null &&
                o.orderDate!
                    .isAfter(thisMonthStart.subtract(const Duration(days: 1))))
            .toList();
        final monthRevenue =
            monthOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
        final monthCost = monthRevenue -
            monthOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));
        final monthProfit =
            monthOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));
        final monthMargin =
            monthRevenue > 0 ? (monthProfit / monthRevenue * 100) : 0;

        // Calculate this year's metrics
        final yearOrders = adminProvider.orders
            .where((o) =>
                o.orderDate != null &&
                o.orderDate!
                    .isAfter(thisYearStart.subtract(const Duration(days: 1))))
            .toList();
        final yearRevenue =
            yearOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
        final yearCost = yearRevenue -
            yearOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));
        final yearProfit =
            yearOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));
        final yearMargin =
            yearRevenue > 0 ? (yearProfit / yearRevenue * 100) : 0;

        // Calculate inventory metrics
        final totalProducts = adminProvider.products.length;
        final lowStockItems =
            adminProvider.products.where((p) => p.stock < 10).length;
        final activeEmployees = adminProvider.employees.length;

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Today's Performance
                const Text(
                  "Today's Performance",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'TODAY\'S ORDERS',
                  '${todayOrders.length}',
                  Icons.shopping_cart,
                  const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'TODAY\'S REVENUE',
                  'BDT ${todayRevenue.toStringAsFixed(2)}',
                  Icons.attach_money,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'TODAY\'S PROFIT',
                  'BDT ${todayProfit.toStringAsFixed(2)}',
                  Icons.trending_up,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 24),

                // This Month
                const Text(
                  'This Month',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'MONTHLY ORDERS',
                  '${monthOrders.length}',
                  Icons.shopping_cart,
                  const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'MONTHLY REVENUE',
                  'BDT ${monthRevenue.toStringAsFixed(2)}',
                  Icons.attach_money,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'MONTHLY COST',
                  'BDT ${monthCost.toStringAsFixed(2)}',
                  Icons.money_off,
                  const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 12),
                _buildStatCardWithMargin(
                  'MONTHLY PROFIT',
                  'BDT ${monthProfit.toStringAsFixed(2)}',
                  '${monthMargin.toStringAsFixed(1)}% margin',
                  Icons.trending_up,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 24),

                // This Year
                const Text(
                  'This Year',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'YEARLY ORDERS',
                  '${yearOrders.length}',
                  Icons.shopping_cart,
                  const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'YEARLY REVENUE',
                  'BDT ${yearRevenue.toStringAsFixed(2)}',
                  Icons.attach_money,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  'YEARLY COST',
                  'BDT ${yearCost.toStringAsFixed(2)}',
                  Icons.money_off,
                  const Color(0xFFF59E0B),
                ),
                const SizedBox(height: 12),
                _buildStatCardWithMargin(
                  'YEARLY PROFIT',
                  'BDT ${yearProfit.toStringAsFixed(2)}',
                  '${yearMargin.toStringAsFixed(1)}% margin',
                  Icons.trending_up,
                  const Color(0xFF10B981),
                ),
                const SizedBox(height: 24),

                // Inventory Overview
                _buildInventoryOverview(totalProducts, lowStockItems),
                const SizedBox(height: 16),

                // Team Overview
                _buildTeamOverview(activeEmployees),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildStatCardWithMargin(
    String title,
    String value,
    String margin,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            margin,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildInventoryOverview(int totalProducts, int lowStockItems) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inventory Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 48,
                color: Color(0xFF3B82F6),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.radio_button_checked,
                        size: 12,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Total Products: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        '$totalProducts',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text(
                        'Low Stock Items: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                      Text(
                        '$lowStockItems',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildTeamOverview(int activeEmployees) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Team Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(
                Icons.people_outline,
                size: 48,
                color: Color(0xFF10B981),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.radio_button_checked,
                        size: 12,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Active Employees: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        '$activeEmployees',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage your team and calculate salaries',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
