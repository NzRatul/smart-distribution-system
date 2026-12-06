import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import 'distributor_dashboard.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String shopName;
  final Map<String, int> quantities; // product id -> qty

  const OrderConfirmationScreen({
    super.key,
    required this.shopName,
    required this.quantities,
  });

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  final noteController = TextEditingController();
  bool submitting = false;

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  // Order lines built from the live product data
  List<Map<String, dynamic>> get lines {
    final result = <Map<String, dynamic>>[];
    widget.quantities.forEach((id, qty) {
      final product = AppData.findProduct(id);
      if (product != null) {
        result.add({
          'name': product['name'],
          'price': product['price'],
          'qty': qty,
        });
      }
    });
    return result;
  }

  double get totalAmount {
    return lines.fold<double>(
      0,
      (sum, line) =>
          sum + (line['price'] as num).toDouble() * (line['qty'] as int),
    );
  }

  void submit() {
    if (submitting) return;

    if (widget.quantities.isEmpty) {
      showMsg(context, 'Please select at least one product.');
      return;
    }

    try {
      final orderId = AppData.addOrder(
        shop: widget.shopName,
        quantities: widget.quantities,
        note: noteController.text.trim(),
      );

      submitting = true;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(orderId: orderId),
        ),
      );
    } catch (e) {
      showMsg(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderLines = lines;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Order')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shopkeeper Details',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.store, color: Colors.blue),
                title: Text(widget.shopName),
                subtitle: const Text('Selected Shopkeeper'),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Expanded(
              child: ListView.builder(
                itemCount: orderLines.length,
                itemBuilder: (context, index) {
                  final line = orderLines[index];
                  final lineTotal =
                      (line['price'] as num) * (line['qty'] as int);

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${line['name']}'),
                    subtitle: Text(
                      'Quantity: ${line['qty']}  x  ${money(line['price'])}',
                    ),
                    trailing: Text(money(lineTotal)),
                  );
                },
              ),
            ),

            // Optional note for the company
            TextField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note for the company (optional)',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),

            const Divider(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  money(totalAmount),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: submit,
                child: const Text('Submit Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;

  const OrderSuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),

              const SizedBox(height: 20),

              const Text(
                'Order Submitted!',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text(
                'Order ID: $orderId',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Your order has been sent to the company.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DistributorDashboard(),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text('Back to Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}