// Small shared helper functions (formatting, snackbar, navigation, dialogs).

import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../screens/login_screen.dart';

String money(num value) => '৳${value.toStringAsFixed(2)}';

Color statusColor(String status) {
  switch (status) {
    case 'Approved':
      return Colors.blue;
    case 'Delivered':
      return Colors.green;
    case 'Declined':
      return Colors.red;
    case 'Cancelled':
      return Colors.grey;
    default:
      return Colors.orange; // Pending
  }
}

void showMsg(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> openScreen(BuildContext context, Widget screen) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => screen),
  );
}

void logout(BuildContext context) {
  AppData.logout();
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Yes',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              confirmText,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}