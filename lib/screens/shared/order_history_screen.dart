// Order history + order details dialog, shared by company and distributor.

import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

// Details dialog with the actions allowed for the current role:
//   Company     : Pending -> Approve / Decline,  Approved -> Mark Delivered
//   Distributor : Pending -> Cancel Order
Future<void> showOrderDialog(
  BuildContext context,
  Map<String, dynamic> order, {
  required bool isCompany,
}) {
  return showDialog(
    context: context,
    builder: (dialogContext) {
      final status = order['status'] as String;
      final note = (order['note'] ?? '') as String;

      void changeStatus(String newStatus) {
        AppData.updateOrderStatus(order, newStatus);
        Navigator.pop(dialogContext);
      }

      return AlertDialog(
        title: Text('Order ${order['id']}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Shop: ${order['shop']}'),
              Text('Distributor: ${order['distributor']}'),
              Text('Date: ${order['date']}'),
              if (note.isNotEmpty) Text('Note: $note'),

              const Divider(height: 24),

              const Text(
                'Products',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),

              const SizedBox(height: 10),

              ...(order['products'] as List).map((product) {
                final lineTotal =
                    (product['price'] as num) * (product['qty'] as int);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${product['name']}  x ${product['qty']}'
                    '  =  ${money(lineTotal)}',
                  ),
                );
              }),

              const Divider(height: 24),

              Text(
                'Total: ${money(order['amount'])}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  const Text('Status: '),
                  Text(
                    status,
                    style: TextStyle(
                      color: statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (isCompany && status == 'Pending') ...[
            TextButton(
              onPressed: () => changeStatus('Declined'),
              child: const Text(
                'Decline',
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () => changeStatus('Approved'),
              child: const Text('Approve'),
            ),
          ],

          if (isCompany && status == 'Approved')
            ElevatedButton(
              onPressed: () => changeStatus('Delivered'),
              child: const Text('Mark Delivered'),
            ),

          if (!isCompany && status == 'Pending')
            TextButton(
              onPressed: () => changeStatus('Cancelled'),
              child: const Text(
                'Cancel Order',
                style: TextStyle(color: Colors.red),
              ),
            ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

class OrderHistoryScreen extends StatefulWidget {
  // true  = company view (all orders)
  // false = distributor view (only the logged-in distributor's orders)
  final bool isCompany;

  const OrderHistoryScreen({super.key, required this.isCompany});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  static const statuses = [
    'All',
    'Pending',
    'Approved',
    'Delivered',
    'Declined',
    'Cancelled',
  ];

  String selectedStatus = 'All';
  String searchQuery = '';

  List<Map<String, dynamic>> get source =>
      widget.isCompany ? AppData.orders : AppData.myOrders;

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.toLowerCase();

    final filteredOrders = source.where((order) {
      final statusOk =
          selectedStatus == 'All' || order['status'] == selectedStatus;
      final text =
          '${order['id']} ${order['shop']} ${order['distributor']}'
              .toLowerCase();
      return statusOk && text.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCompany ? 'All Orders' : 'My Order History'),
      ),
      body: Column(
        children: [
          SearchField(
            hint: widget.isCompany
                ? 'Search by order, shop or distributor...'
                : 'Search by order or shop...',
            onChanged: (value) => setState(() => searchQuery = value),
          ),

          // Status filter chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: statuses.map((status) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status),
                    selected: selectedStatus == status,
                    onSelected: (_) {
                      setState(() => selectedStatus = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: filteredOrders.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: 'No orders found',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      final status = order['status'] as String;

                      final lines = [
                        'Shop: ${order['shop']}',
                        if (widget.isCompany)
                          'Distributor: ${order['distributor']}',
                        '${order['date']}  •  ${money(order['amount'])}',
                      ];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.receipt_long),
                          ),
                          title: Text(
                            '${order['id']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(lines.join('\n')),
                          isThreeLine: widget.isCompany,
                          trailing: Text(
                            status,
                            style: TextStyle(
                              color: statusColor(status),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () async {
                            await showOrderDialog(
                              context,
                              order,
                              isCompany: widget.isCompany,
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}