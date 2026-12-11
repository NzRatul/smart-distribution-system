import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/form_dialog.dart';

class ShopManagementScreen extends StatefulWidget {
  const ShopManagementScreen({super.key});

  @override
  State<ShopManagementScreen> createState() => _ShopManagementScreenState();
}

class _ShopManagementScreenState extends State<ShopManagementScreen> {
  String searchQuery = '';

  List<Map<String, String>> get shops => AppData.shops;

  Future<void> showShopDialog({Map<String, String>? shop}) async {
    final values = await showFormDialog(
      context,
      title: shop == null ? 'Add Shop' : 'Edit Shop',
      fields: [
        FieldSpec('name', 'Shop Name', initial: shop?['name'] ?? ''),
        FieldSpec('owner', 'Owner Name', initial: shop?['owner'] ?? ''),
        FieldSpec(
          'phone',
          'Phone',
          initial: shop?['phone'] ?? '',
          keyboard: TextInputType.phone,
        ),
        FieldSpec('address', 'Address', initial: shop?['address'] ?? ''),
      ],
      validate: (v) {
        if (v['name']!.isEmpty) return 'Enter the shop name';
        if (v['owner']!.isEmpty) return 'Enter the owner name';

        final duplicate = shops.any(
          (s) =>
              s != shop &&
              s['name']!.toLowerCase() == v['name']!.toLowerCase(),
        );
        if (duplicate) return 'A shop with this name already exists';

        return null;
      },
    );

    if (values == null) return;

    setState(() {
      if (shop == null) {
        AppData.addShop(values);
      } else {
        shop['name'] = values['name']!;
        shop['owner'] = values['owner']!;
        shop['phone'] = values['phone']!;
        shop['address'] = values['address']!;
      }
    });
  }

  Future<void> deleteShop(Map<String, String> shop) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete Shop?',
      message: 'Delete ${shop['name']}? Its old orders will stay in the history.',
      confirmText: 'Delete',
    );

    if (ok && mounted) {
      setState(() => AppData.removeShop(shop));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = shops.where((shop) {
      final text = '${shop['name']} ${shop['owner']}'.toLowerCase();
      return text.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Shop Management')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showShopDialog(),
        icon: const Icon(Icons.add_business),
        label: const Text('Add Shop'),
      ),

      body: Column(
        children: [
          SearchField(
            hint: 'Search shops...',
            onChanged: (value) => setState(() => searchQuery = value),
          ),
          Expanded(
            child: shown.isEmpty
                ? const EmptyState(
                    icon: Icons.store_outlined,
                    message: 'No shops found',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final shop = shown[index];
                      final orderCount = AppData.orders
                          .where((o) => o['shop'] == shop['name'])
                          .length;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.store)),
                          title: Text(
                            shop['name']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Owner: ${shop['owner']}\n'
                            'Phone: ${shop['phone']}\n'
                            '${shop['address']}  •  $orderCount orders',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                showShopDialog(shop: shop);
                              } else if (value == 'delete') {
                                deleteShop(shop);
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