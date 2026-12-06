import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../shared/order_history_screen.dart';
import 'distributor_management_screen.dart';
import 'product_management_screen.dart';
import 'sales_analytics_screen.dart';
import 'shop_management_screen.dart';

class CompanyDashboard extends StatefulWidget {
  const CompanyDashboard({super.key});

  @override
  State<CompanyDashboard> createState() => _CompanyDashboardState();
}

class _CompanyDashboardState extends State<CompanyDashboard> {
  List<Map<String, dynamic>> get orders => AppData.orders;

  int count(String status) => AppData.countByStatus(status);

  // Open a screen, then refresh the numbers when coming back
  Future<void> _go(Widget screen) async {
    await openScreen(context, screen);
    if (mounted) setState(() {});
  }

  Widget _menuTile(
    IconData icon,
    String title,
    String subtitle,
    Widget screen,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _go(screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowStock = AppData.lowStockProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Dashboard'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overview',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            statsGrid([
              StatCard(
                title: 'Total Orders',
                value: '${orders.length}',
                icon: Icons.shopping_bag,
                color: Colors.blue,
              ),
              StatCard(
                title: 'Pending Orders',
                value: '${count('Pending')}',
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
              StatCard(
                title: 'Approved Orders',
                value: '${count('Approved')}',
                icon: Icons.check_circle,
                color: Colors.blue,
              ),
              StatCard(
                title: 'Delivered Orders',
                value: '${count('Delivered')}',
                icon: Icons.local_shipping,
                color: Colors.green,
              ),
            ]),

            const SizedBox(height: 12),

            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Total Sales'),
                subtitle: Text(
                  money(AppData.totalSales),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                trailing: const Text(
                  'Declined and\ncancelled\nexcluded',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ),
            ),

            // Low stock warning
            if (lowStock.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            'Low stock',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...lowStock.map((product) {
                        return Text(
                          '${product['name']}: only ${product['stock']} left',
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            const Text(
              'Management',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            _menuTile(
              Icons.receipt_long,
              'All Orders',
              '${count('Pending')} waiting for approval',
              const OrderHistoryScreen(isCompany: true),
            ),
            _menuTile(
              Icons.inventory,
              'Product Management',
              '${AppData.products.length} products',
              const ProductManagementScreen(),
            ),
            _menuTile(
              Icons.store,
              'Shop Management',
              '${AppData.shops.length} shops',
              const ShopManagementScreen(),
            ),
            _menuTile(
              Icons.people,
              'Distributor Management',
              '${AppData.distributors.length} distributors',
              const DistributorManagementScreen(),
            ),
            _menuTile(
              Icons.analytics,
              'Sales Analytics',
              'Best sellers and revenue',
              const SalesAnalyticsScreen(),
            ),

            const SizedBox(height: 25),

            const Text(
              'Recent Orders',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            if (orders.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('No orders received yet.'),
                ),
              )
            else
              ...orders.take(5).map((order) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long, color: Colors.blue),
                    title: Text('${order['shop']}'),
                    subtitle: Text(
                      '${order['id']} • ${order['distributor']}\n'
                      'Status: ${order['status']}',
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      money(order['amount']),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      await showOrderDialog(context, order, isCompany: true);
                      if (mounted) setState(() {});
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}