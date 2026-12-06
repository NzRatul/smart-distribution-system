import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../shared/order_history_screen.dart';
import 'order_screen.dart';

class DistributorDashboard extends StatefulWidget {
  const DistributorDashboard({super.key});

  @override
  State<DistributorDashboard> createState() => _DistributorDashboardState();
}

class _DistributorDashboardState extends State<DistributorDashboard> {
  // Open a screen, then refresh the stats when coming back
  Future<void> _go(Widget screen) async {
    await openScreen(context, screen);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mine = AppData.myOrders;
    int count(String status) =>
        mine.where((order) => order['status'] == status).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Distributor Dashboard'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Welcome, ${AppData.currentName}!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          const Text(
            'Manage your shop orders easily.',
            style: TextStyle(color: Colors.grey, fontSize: 15),
          ),

          const SizedBox(height: 20),

          statsGrid([
            StatCard(
              title: 'My Orders',
              value: '${mine.length}',
              icon: Icons.shopping_bag,
              color: Colors.blue,
            ),
            StatCard(
              title: 'Pending',
              value: '${count('Pending')}',
              icon: Icons.pending_actions,
              color: Colors.orange,
            ),
            StatCard(
              title: 'Approved',
              value: '${count('Approved')}',
              icon: Icons.check_circle,
              color: Colors.blue,
            ),
            StatCard(
              title: 'Delivered',
              value: '${count('Delivered')}',
              icon: Icons.local_shipping,
              color: Colors.green,
            ),
          ]),

          const SizedBox(height: 20),

          // Create Order Card
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.add_shopping_cart,
                color: Colors.blue,
                size: 35,
              ),
              title: const Text('Create New Order'),
              subtitle: const Text('Add products and quantities'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _go(const OrderScreen()),
            ),
          ),

          // Order History Card
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.history,
                color: Colors.green,
                size: 35,
              ),
              title: const Text('Order History'),
              subtitle: const Text('View and track your orders'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _go(const OrderHistoryScreen(isCompany: false)),
            ),
          ),
        ],
      ),
    );
  }
}