import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import 'order_confirmation_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String? selectedShop;
  String searchQuery = '';

  // product id -> quantity. Kept locally, so leaving this screen
  // without submitting never changes the shared product list.
  final Map<String, int> quantities = {};

  final qtyController = TextEditingController();

  List<Map<String, dynamic>> get products => AppData.products;

  @override
  void initState() {
    super.initState();
    if (AppData.shops.isNotEmpty) {
      selectedShop = AppData.shops.first['name'];
    }
  }

  @override
  void dispose() {
    qtyController.dispose();
    super.dispose();
  }

  int get totalItems => quantities.values.fold<int>(0, (sum, q) => sum + q);

  double get totalPrice {
    double total = 0;
    quantities.forEach((id, qty) {
      final product = AppData.findProduct(id);
      if (product != null) {
        total += (product['price'] as num).toDouble() * qty;
      }
    });
    return total;
  }

  void setQty(Map<String, dynamic> product, int value) {
    final stock = product['stock'] as int;
    final id = product['id'] as String;

    if (value > stock) {
      showMsg(context, 'Only $stock units available!');
      value = stock;
    }
    if (value < 0) value = 0;

    setState(() {
      if (value == 0) {
        quantities.remove(id);
      } else {
        quantities[id] = value;
      }
    });
  }

  // Tap the number to type a large quantity directly
  Future<void> enterQty(Map<String, dynamic> product) async {
    qtyController.text = '${quantities[product['id']] ?? 0}';

    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('${product['name']}'),
          content: TextField(
            controller: qtyController,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity (max ${product['stock']})',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  int.tryParse(qtyController.text.trim()) ?? 0,
                );
              },
              child: const Text('Set'),
            ),
          ],
        );
      },
    );

    if (value != null && mounted) setQty(product, value);
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      return product['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Create New Order')),
      body: Column(
        children: [
          // Shopkeeper selection
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: AppData.shops.isEmpty
                ? const Text(
                    'No shops available. Ask the company to add shops first.',
                    style: TextStyle(color: Colors.red),
                  )
                : InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Select Shopkeeper',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedShop,
                        items: AppData.shops.map((shop) {
                          return DropdownMenuItem<String>(
                            value: shop['name'],
                            child: Text(shop['name']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedShop = value);
                          }
                        },
                      ),
                    ),
                  ),
          ),

          // Product search
          SearchField(
            hint: 'Search products...',
            onChanged: (value) => setState(() => searchQuery = value),
          ),

          // Product list
          Expanded(
            child: filteredProducts.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    message: 'No products found',
                  )
                : ListView.builder(
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final stock = product['stock'] as int;
                      final qty = quantities[product['id']] ?? 0;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text('${product['name']}'),
                          subtitle: Text(
                            stock == 0
                                ? 'Out of stock'
                                : 'Price: ${money(product['price'])}'
                                    '  |  Stock: $stock',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Decrease quantity
                              IconButton(
                                onPressed: qty > 0
                                    ? () => setQty(product, qty - 1)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                              ),

                              // Tap to type a quantity
                              InkWell(
                                onTap: stock > 0
                                    ? () => enterQty(product)
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    '$qty',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              // Increase quantity
                              IconButton(
                                onPressed: stock > 0
                                    ? () => setQty(product, qty + 1)
                                    : null,
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Order summary
          Material(
            elevation: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Items'),
                        Text(
                          '$totalItems',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount'),
                        Text(
                          money(totalPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: totalItems > 0 && selectedShop != null
                            ? () {
                                openScreen(
                                  context,
                                  OrderConfirmationScreen(
                                    shopName: selectedShop!,
                                    quantities:
                                        Map<String, int>.from(quantities),
                                  ),
                                );
                              }
                            : null,
                        child: const Text('Continue to Confirmation'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}