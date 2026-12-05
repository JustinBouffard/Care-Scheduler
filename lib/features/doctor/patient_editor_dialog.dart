import 'package:flutter/material.dart';

import '../../models/patient.dart';

class PatientEditorDialog extends StatefulWidget {
  const PatientEditorDialog({super.key});

  @override
  State<PatientEditorDialog> createState() => _PatientEditorDialogState();
}

class _PatientEditorDialogState extends State<PatientEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _detailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PatientDraft(
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        detail: _detailController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add patient'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Patient name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a patient name.'
                    : null,
              ),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
                validator: (value) {
                  final age = int.tryParse(value?.trim() ?? '');
                  if (age == null || age < 1 || age > 120) {
                    return 'Enter an age from 1 to 120.';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _detailController,
                decoration: const InputDecoration(
                  labelText: 'Care details (optional)',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Add patient')),
      ],
    );
  }
}
