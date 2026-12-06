// Reusable add/edit form dialog (used for products, shops and distributors).

import 'package:flutter/material.dart';

class FieldSpec {
  final String key;
  final String label;
  final String initial;
  final TextInputType keyboard;
  final bool obscure;

  const FieldSpec(
    this.key,
    this.label, {
    this.initial = '',
    this.keyboard = TextInputType.text,
    this.obscure = false,
  });
}

// Returns the entered values, or null if the user cancelled.
// [validate] returns an error message to show, or null when everything is OK.
Future<Map<String, String>?> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  String? Function(Map<String, String> values)? validate,
}) {
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => _FormDialog(
      title: title,
      fields: fields,
      validate: validate,
    ),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FieldSpec> fields;
  final String? Function(Map<String, String> values)? validate;

  const _FormDialog({
    required this.title,
    required this.fields,
    this.validate,
  });

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final Map<String, TextEditingController> controllers = {
    for (final f in widget.fields) f.key: TextEditingController(text: f.initial),
  };

  String? error;

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void submit() {
    final values = {
      for (final entry in controllers.entries) entry.key: entry.value.text.trim(),
    };

    final message = widget.validate?.call(values);
    if (message != null) {
      setState(() => error = message);
      return;
    }

    Navigator.pop(context, values);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in widget.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controllers[f.key],
                  keyboardType: f.keyboard,
                  obscureText: f.obscure,
                  decoration: InputDecoration(labelText: f.label),
                ),
              ),
            if (error != null)
              Text(
                error!,
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}