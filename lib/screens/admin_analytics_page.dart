import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  DateTime _startDate = DateTime(2024, 1, 1);
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      adminProvider.loadProducts();
      adminProvider.loadOrders();
      adminProvider.loadEmployees();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, child) {
        // Filter orders by date range
        final filteredOrders = adminProvider.orders.where((order) {
          final dateToCheck = order.orderDate ?? order.createdAt;
          return dateToCheck
                  .isAfter(_startDate.subtract(const Duration(days: 1))) &&
              dateToCheck.isBefore(_endDate.add(const Duration(days: 1)));
        }).toList();

        // Calculate metrics
        final totalRevenue =
            filteredOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);
        final totalProfit =
            filteredOrders.fold<double>(0, (sum, o) => sum + (o.profit ?? 0));
        final totalCost = totalRevenue - totalProfit;
        final margin =
            totalRevenue > 0 ? (totalProfit / totalRevenue * 100) : 0;

        // Calculate inventory
        final totalProducts = adminProvider.products.length;
        final lowStockItems =
            adminProvider.products.where((p) => p.stock < 10).length;
        final inventoryValue = adminProvider.products
            .fold<double>(0, (sum, p) => sum + (p.cost * p.stock));
        final potentialRevenue = adminProvider.products
            .fold<double>(0, (sum, p) => sum + (p.price * p.stock));

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analytics & Reports',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildDateSelector(
                        _startDate,
                        (date) => setState(() => _startDate = date),
                      ),
                      const Text(
                        'to',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      _buildDateSelector(
                        _endDate,
                        (date) => setState(() => _endDate = date),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Top Stats
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 150, maxWidth: 250),
                            child: _buildStatCard(
                              'Total Revenue',
                              'BDT ${totalRevenue.toStringAsFixed(2)}',
                              Colors.blue,
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 150, maxWidth: 250),
                            child: _buildStatCard(
                              'Total Costs',
                              'BDT ${totalCost.toStringAsFixed(2)}',
                              Colors.orange,
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 150, maxWidth: 250),
                            child: _buildStatCardWithMargin(
                              'Gross Profit',
                              'BDT ${totalProfit.toStringAsFixed(2)}',
                              '${margin.toStringAsFixed(2)}% margin',
                              Colors.green,
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                                minWidth: 150, maxWidth: 250),
                            child: _buildStatCardWithMargin(
                              'Net Profit',
                              'BDT ${totalProfit.toStringAsFixed(2)}',
                              '${margin.toStringAsFixed(2)}% margin',
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Charts Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildSalesProfitTrends(filteredOrders),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child:
                                _buildProductCategories(adminProvider.products),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Bottom Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTopProducts(adminProvider.products),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildInventorySummary(
                              totalProducts,
                              lowStockItems,
                              inventoryValue,
                              potentialRevenue,
                              adminProvider.products,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateSelector(DateTime date, Function(DateTime) onDateSelected) {
    return ElevatedButton(
      onPressed: () async {
        final selectedDate = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (selectedDate != null) {
          onDateSelected(selectedDate);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2937),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 16),
          const SizedBox(width: 8),
          Text(DateFormat('dd-MMM-yyyy').format(date)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardWithMargin(
    String title,
    String value,
    String margin,
    Color color,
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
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

  Widget _buildSalesProfitTrends(List<dynamic> orders) {
    // Group orders by month
    final monthlyData = <int, Map<String, double>>{};

    for (var order in orders) {
      final date = order.orderDate ?? order.createdAt;
      final month = date.month - 1; // 0-indexed for chart

      if (!monthlyData.containsKey(month)) {
        monthlyData[month] = {'revenue': 0, 'profit': 0};
      }

      monthlyData[month]!['revenue'] =
          (monthlyData[month]!['revenue'] ?? 0) + order.totalAmount;
      monthlyData[month]!['profit'] =
          (monthlyData[month]!['profit'] ?? 0) + (order.profit ?? 0);
    }

    // Create spots for the chart
    final revenueSpots = <FlSpot>[];
    final profitSpots = <FlSpot>[];
    double maxY = 1000;

    for (int i = 0; i < 12; i++) {
      final revenue = monthlyData[i]?['revenue'] ?? 0;
      final profit = monthlyData[i]?['profit'] ?? 0;

      revenueSpots.add(FlSpot(i.toDouble(), revenue));
      profitSpots.add(FlSpot(i.toDouble(), profit));

      if (revenue > maxY) maxY = revenue;
      if (profit > maxY) maxY = profit;
    }

    // Round up maxY to nearest thousand
    maxY = ((maxY / 1000).ceil() * 1000).toDouble();
    if (maxY < 1000) maxY = 1000;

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
            'Sales & Profit Trends',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: orders.isEmpty
                ? const Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 5000,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.shade200,
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              const months = [
                                'Jan',
                                'Feb',
                                'Mar',
                                'Apr',
                                'May',
                                'Jun',
                                'Jul',
                                'Aug',
                                'Sep',
                                'Oct',
                                'Nov',
                                'Dec'
                              ];
                              if (value.toInt() >= 0 &&
                                  value.toInt() < months.length) {
                                return Text(
                                  months[value.toInt()],
                                  style: const TextStyle(fontSize: 12),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 50,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${(value / 1000).toStringAsFixed(0)}k',
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: 11,
                      minY: 0,
                      maxY: maxY,
                      lineBarsData: [
                        // Revenue line
                        LineChartBarData(
                          spots: revenueSpots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(show: false),
                        ),
                        // Profit line
                        LineChartBarData(
                          spots: profitSpots,
                          isCurved: true,
                          color: Colors.green,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend('Revenue', Colors.blue),
              const SizedBox(width: 24),
              _buildLegend('Profit', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 3,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildProductCategories(List<dynamic> products) {
    // Group products by category
    final categoryGroups = <String, int>{};
    for (var product in products) {
      categoryGroups[product.category] =
          (categoryGroups[product.category] ?? 0) + 1;
    }

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.red,
      Colors.yellow.shade700,
      Colors.teal,
      Colors.pink
    ];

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
            'Product Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: categoryGroups.isEmpty
                ? const Center(
                    child: Text(
                      'No products available',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                      sections: categoryGroups.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        final index = entry.key;
                        final categoryEntry = entry.value;
                        return PieChartSectionData(
                          value: categoryEntry.value.toDouble(),
                          color: colors[index % colors.length],
                          title: '',
                          radius: 60,
                        );
                      }).toList(),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                categoryGroups.entries.toList().asMap().entries.map((entry) {
              final index = entry.key;
              final categoryEntry = entry.value;
              return _buildCategoryLegend(
                categoryEntry.key,
                colors[index % colors.length],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildTopProducts(List<dynamic> products) {
    // Sort by price * stock (potential revenue) and take top 5
    final sortedProducts = [...products];
    sortedProducts.sort((a, b) {
      final aRevenue = a.price * a.stock;
      final bRevenue = b.price * b.stock;
      return bRevenue.compareTo(aRevenue);
    });
    final topProducts = sortedProducts.take(5).toList();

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
            'Top Products by Potential Revenue',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: topProducts.isEmpty
                ? const Center(
                    child: Text(
                      'No products available',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: topProducts.length,
                    itemBuilder: (context, index) {
                      final product = topProducts[index];
                      final revenue = product.price * product.stock;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BDT ${revenue.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySummary(
    int totalProducts,
    int lowStockItems,
    double inventoryValue,
    double potentialRevenue,
    List<dynamic> products,
  ) {
    // Get low stock products
    final lowStockProducts =
        products.where((p) => p.stock < 10).take(2).toList();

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
            'Inventory Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    '$totalProducts',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                  const Text(
                    'Total Products',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'BDT ${inventoryValue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  const Text(
                    'Inventory Value',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    '$lowStockItems',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                  const Text(
                    'Low Stock Items',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'BDT ${potentialRevenue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                  const Text(
                    'Potential Revenue',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (lowStockProducts.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Low Stock Alert',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...lowStockProducts.map((product) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF92400E),
                              ),
                            ),
                            Text(
                              'Stock: ${product.stock}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
