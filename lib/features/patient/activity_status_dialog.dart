import 'package:flutter/material.dart';

import '../../models/entry.dart';

class ActivityStatusUpdate {
  final EntryStatus status;
  final String comment;

  const ActivityStatusUpdate({required this.status, required this.comment});
}

class ActivityStatusDialog extends StatefulWidget {
  final Entry entry;

  const ActivityStatusDialog({super.key, required this.entry});

  @override
  State<ActivityStatusDialog> createState() => _ActivityStatusDialogState();
}

class _ActivityStatusDialogState extends State<ActivityStatusDialog> {
  late EntryStatus _status = widget.entry.status == EntryStatus.scheduled
      ? EntryStatus.completed
      : widget.entry.status;
  late final _commentController = TextEditingController(
    text: widget.entry.patientComment,
  );

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update activity status'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<EntryStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(
                  value: EntryStatus.completed,
                  child: Text('Completed'),
                ),
                DropdownMenuItem(
                  value: EntryStatus.missed,
                  child: Text('Missed'),
                ),
                DropdownMenuItem(
                  value: EntryStatus.issue,
                  child: Text('Issue reported'),
                ),
              ],
              onChanged: (status) {
                if (status != null) setState(() => _status = status);
              },
            ),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
              ),
              minLines: 1,
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            ActivityStatusUpdate(
              status: _status,
              comment: _commentController.text.trim(),
            ),
          ),
          child: const Text('Save update'),
        ),
      ],
    );
  }
}
