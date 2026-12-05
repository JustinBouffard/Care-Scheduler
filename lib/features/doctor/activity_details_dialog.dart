import 'package:flutter/material.dart';

import '../../models/entry.dart';
import 'activity_editor_dialog.dart';

enum ActivityDetailsAction { edit, delete, reportUpdate }

class ActivityDetailsDialog extends StatelessWidget {
  final Entry entry;
  final bool doctorView;
  final bool backToUpdates;

  const ActivityDetailsDialog({
    super.key,
    required this.entry,
    this.doctorView = false,
    this.backToUpdates = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = entryStatusColor(entry.status);
    final statusTag = Chip(
      label: Text(entry.status.label),
      backgroundColor: _statusBackground(entry.status),
      labelStyle: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
      side: BorderSide.none,
    );
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 0, 0),
      title: SizedBox(
        width: 500,
        height: 48,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(right: 150),
                child: Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: statusTag,
              ),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailLine(
                label: 'Type',
                value: switch (entry.type) {
                  EntryType.appointment => 'Appointment',
                  EntryType.medication => 'Medication',
                  EntryType.other => 'Other activity',
                },
              ),
              _DetailLine(
                label: 'When',
                value: '${formatEntryDate(entry.when)} · ${entry.time}',
              ),
              if (entry.location.isNotEmpty)
                _DetailLine(label: 'Location', value: entry.location),
              if (entry.dosage.isNotEmpty)
                _DetailLine(label: 'Dosage', value: entry.dosage),
              if (entry.instructions.isNotEmpty)
                _DetailLine(label: 'Instructions', value: entry.instructions),
              if (entry.description.isNotEmpty)
                _DetailLine(label: 'Description', value: entry.description),
              const SizedBox(height: 8),
              if (entry.patientComment.isNotEmpty)
                _DetailLine(
                  label: 'Patient comment',
                  value: entry.patientComment,
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (doctorView)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () =>
                Navigator.pop(context, ActivityDetailsAction.delete),
            child: const Text('Delete'),
          )
        else
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        if (doctorView)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(backToUpdates ? 'Back' : 'Close'),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            doctorView
                ? ActivityDetailsAction.edit
                : ActivityDetailsAction.reportUpdate,
          ),
          child: Text(doctorView ? 'Edit activity' : 'Report update'),
        ),
      ],
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actionsOverflowAlignment: OverflowBarAlignment.end,
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _DetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value),
        ],
      ),
    );
  }
}

Color _statusBackground(EntryStatus status) => switch (status) {
  EntryStatus.missed => const Color(0xFFFFE4E4),
  EntryStatus.issue => const Color(0xFFFFF1C2),
  EntryStatus.scheduled => const Color(0xFFE9E7EE),
  EntryStatus.completed => const Color(0xFFE2F1E5),
};
