import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/form_dialog.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  String searchQuery = '';

  List<Map<String, dynamic>> get products => AppData.products;

  Future<void> showProductDialog({Map<String, dynamic>? product}) async {
    final values = await showFormDialog(
      context,
      title: product == null ? 'Add Product' : 'Edit Product',
      fields: [
        FieldSpec(
          'name',
          'Product Name',
          initial: product == null ? '' : '${product['name']}',
        ),
        FieldSpec(
          'price',
          'Price (৳)',
          initial: product == null ? '' : '${product['price']}',
          keyboard: TextInputType.number,
        ),
        FieldSpec(
          'stock',
          'Stock Quantity',
          initial: product == null ? '' : '${product['stock']}',
          keyboard: TextInputType.number,
        ),
      ],
      validate: (v) {
        final price = double.tryParse(v['price']!);
        final stock = int.tryParse(v['stock']!);

        if (v['name']!.isEmpty) return 'Enter a product name';
        if (price == null || price <= 0) return 'Enter a valid price';
        if (stock == null || stock < 0) return 'Enter a valid stock quantity';

        final duplicate = products.any(
          (p) =>
              p != product &&
              p['name'].toString().toLowerCase() == v['name']!.toLowerCase(),
        );
        if (duplicate) return 'This product already exists';

        return null;
      },
    );

    if (values == null) return;

    final name = values['name']!;
    final price = double.parse(values['price']!);
    final stock = int.parse(values['stock']!);

    setState(() {
      if (product == null) {
        products.add({
          'id': AppData.newProductId(),
          'name': name,
          'price': price,
          'stock': stock,
        });
      } else {
        product['name'] = name;
        product['price'] = price;
        product['stock'] = stock;
      }
    });
  }

  Future<void> deleteProduct(Map<String, dynamic> product) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete Product?',
      message: 'Are you sure you want to delete ${product['name']}?',
      confirmText: 'Delete',
    );

    if (ok && mounted) {
      setState(() => products.remove(product));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = products.where((product) {
      return product['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Product Management')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),

      body: Column(
        children: [
          SearchField(
            hint: 'Search products...',
            onChanged: (value) => setState(() => searchQuery = value),
          ),
          Expanded(
            child: shown.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    message: 'No products found',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final product = shown[index];
                      final stock = product['stock'] as int;
                      final isLow = stock < AppData.lowStockLimit;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.inventory_2),
                          ),
                          title: Text(
                            '${product['name']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Price: ${money(product['price'])}  |  '
                            'Stock: $stock${isLow ? '  (low)' : ''}',
                            style: TextStyle(
                              color: isLow ? Colors.red : null,
                            ),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                showProductDialog(product: product);
                              } else if (value == 'delete') {
                                deleteProduct(product);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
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