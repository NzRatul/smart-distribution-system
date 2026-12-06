import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class SalesAnalyticsScreen extends StatelessWidget {
  const SalesAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sold = AppData.unitsSoldByProduct().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final shopRevenue = AppData.revenueByShop().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sold.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sales Analytics')),
        body: const EmptyState(
          icon: Icons.analytics_outlined,
          message: 'No sales yet.\nAnalytics will appear after the first order.',
        ),
      );
    }

    final totalUnits = sold.fold<int>(0, (sum, e) => sum + e.value);
    final best = sold.first;
    final slowest = sold.last;
    final maxUnits = best.value;

    var insight = 'Business Insight: ${best.key} is the best-selling product '
        '(${best.value} units), so the company can plan higher production '
        'for it.';
    if (sold.length > 1) {
      insight += ' ${slowest.key} sells the slowest (${slowest.value} units).';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sales Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Sales Overview',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          // Revenue card
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(
                Icons.currency_exchange,
                color: Colors.green,
                size: 35,
              ),
              title: const Text('Total Revenue'),
              subtitle: Text(
                'From ${AppData.validOrders.length} orders '
                '(declined and cancelled excluded)',
              ),
              trailing: Text(
                money(AppData.totalSales),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          statsGrid([
            StatCard(
              title: 'Units Sold',
              value: '$totalUnits',
              icon: Icons.inventory,
              color: Colors.blue,
            ),
            StatCard(
              title: 'Best Seller',
              value: best.key,
              icon: Icons.emoji_events,
              color: Colors.orange,
            ),
          ]),

          const SizedBox(height: 25),

          const Text(
            'Most Selling Products',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          const Text(
            'Units sold per product',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 16),

          // Bar chart (longest bar = best seller)
          ...sold.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text('${item.value} units'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: item.value / maxUnits,
                      minHeight: 14,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          const Text(
            'Top Shops by Revenue',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          ...shopRevenue.take(5).map((entry) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.store, color: Colors.blue),
                title: Text(entry.key),
                trailing: Text(
                  money(entry.value),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(insight),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}