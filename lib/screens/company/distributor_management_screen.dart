import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/form_dialog.dart';

class DistributorManagementScreen extends StatefulWidget {
  const DistributorManagementScreen({super.key});

  @override
  State<DistributorManagementScreen> createState() =>
      _DistributorManagementScreenState();
}

class _DistributorManagementScreenState
    extends State<DistributorManagementScreen> {
  String searchQuery = '';

  List<Map<String, String>> get distributors => AppData.distributors;

  // Add a new distributor (also creates their login account)
  Future<void> addDistributor() async {
    final values = await showFormDialog(
      context,
      title: 'Add Distributor',
      fields: const [
        FieldSpec('name', 'Name'),
        FieldSpec('phone', 'Phone', keyboard: TextInputType.phone),
        FieldSpec('area', 'Area'),
        FieldSpec('email', 'Login Email', keyboard: TextInputType.emailAddress),
        FieldSpec('password', 'Password (min 6 characters)', obscure: true),
      ],
      validate: (v) {
        if (v['name']!.isEmpty) return 'Enter the distributor name';
        if (v['area']!.isEmpty) return 'Enter the area';
        if (!v['email']!.contains('@') || !v['email']!.contains('.')) {
          return 'Enter a valid email';
        }
        if (v['password']!.length < 6) {
          return 'Password must be at least 6 characters';
        }
        if (AppData.distributors.any(
          (d) => d['name']!.toLowerCase() == v['name']!.toLowerCase(),
        )) {
          return 'A distributor with this name already exists';
        }
        if (AppData.users.any(
          (u) => u['email'] == v['email']!.toLowerCase(),
        )) {
          return 'This email is already used';
        }
        return null;
      },
    );

    if (values == null) return;

    setState(() {
      AppData.addDistributor(
        name: values['name']!,
        phone: values['phone']!,
        area: values['area']!,
        email: values['email']!,
        password: values['password']!,
      );
    });
  }

  // Edit phone and area (the name stays fixed because orders use it)
  Future<void> editDistributor(Map<String, String> distributor) async {
    final values = await showFormDialog(
      context,
      title: 'Edit ${distributor['name']}',
      fields: [
        FieldSpec(
          'phone',
          'Phone',
          initial: distributor['phone'] ?? '',
          keyboard: TextInputType.phone,
        ),
        FieldSpec('area', 'Area', initial: distributor['area'] ?? ''),
      ],
      validate: (v) => v['area']!.isEmpty ? 'Enter the area' : null,
    );

    if (values == null) return;

    setState(() {
      distributor['phone'] = values['phone']!;
      distributor['area'] = values['area']!;
    });
  }

  Future<void> toggleStatus(Map<String, String> distributor) async {
    final isActive = distributor['status'] == 'Active';

    final ok = await confirmDialog(
      context,
      title: isActive ? 'Deactivate?' : 'Activate?',
      message: isActive
          ? '${distributor['name']} will not be able to log in.'
          : '${distributor['name']} will be able to log in again.',
      confirmText: isActive ? 'Deactivate' : 'Activate',
    );

    if (ok && mounted) {
      setState(() {
        distributor['status'] = isActive ? 'Inactive' : 'Active';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = distributors.where((d) {
      final text = '${d['name']} ${d['area']}'.toLowerCase();
      return text.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Distributor Management')),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addDistributor,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Distributor'),
      ),

      body: Column(
        children: [
          SearchField(
            hint: 'Search distributors...',
            onChanged: (value) => setState(() => searchQuery = value),
          ),
          Expanded(
            child: shown.isEmpty
                ? const EmptyState(
                    icon: Icons.people_outline,
                    message: 'No distributors found',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final distributor = shown[index];
                      final isActive = distributor['status'] == 'Active';
                      final orderCount = AppData.orders
                          .where((o) => o['distributor'] == distributor['name'])
                          .length;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            distributor['name']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Phone: ${distributor['phone']}\n'
                            'Area: ${distributor['area']}  •  $orderCount orders',
                          ),
                          isThreeLine: true,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                distributor['status']!,
                                style: TextStyle(
                                  color: isActive ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(
                                height: 24,
                                child: PopupMenuButton<String>(
                                  padding: EdgeInsets.zero,
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      editDistributor(distributor);
                                    } else if (value == 'status') {
                                      toggleStatus(distributor);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'status',
                                      child: Text(
                                        isActive ? 'Deactivate' : 'Activate',
                                      ),
                                    ),
                                  ],
                                ),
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