import 'package:flutter/material.dart';

import '../../models/entry.dart';

class ActivityEditorDialog extends StatefulWidget {
  final Entry? initialEntry;
  final DateTime defaultDate;

  const ActivityEditorDialog({
    super.key,
    this.initialEntry,
    required this.defaultDate,
  });

  @override
  State<ActivityEditorDialog> createState() => _ActivityEditorDialogState();
}

class _ActivityEditorDialogState extends State<ActivityEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.initialEntry?.title ?? '',
  );
  late final _locationController = TextEditingController(
    text: widget.initialEntry?.location ?? '',
  );
  late final _dosageController = TextEditingController(
    text: widget.initialEntry?.dosage ?? '',
  );
  late final _instructionsController = TextEditingController(
    text: widget.initialEntry?.instructions ?? '',
  );
  late final _descriptionController = TextEditingController(
    text: widget.initialEntry?.description ?? '',
  );
  late EntryType _type = widget.initialEntry?.type ?? EntryType.appointment;
  late EntryStatus _status =
      widget.initialEntry?.status ?? EntryStatus.scheduled;
  late DateTime _when =
      widget.initialEntry?.when ?? _defaultActivityTime(widget.defaultDate);
  String? _timeError;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _when.isBefore(today) ? today : _when,
      firstDate: today,
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        _when = DateTime(
          date.year,
          date.month,
          date.day,
          _when.hour,
          _when.minute,
        );
        _timeError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (time != null) {
      setState(() {
        _when = DateTime(
          _when.year,
          _when.month,
          _when.day,
          time.hour,
          time.minute,
        );
        _timeError = null;
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.initialEntry == null &&
        !isFutureActivityTime(_when, DateTime.now())) {
      setState(() => _timeError = 'Choose a future date and time.');
      return;
    }

    Navigator.pop(
      context,
      Entry(
        _titleController.text.trim(),
        _type,
        _when,
        location: _locationController.text.trim(),
        dosage: _dosageController.text.trim(),
        instructions: _instructionsController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
        patientComment: widget.initialEntry?.patientComment ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialEntry != null;
    final canReviewStatus =
        isEditing &&
        (_when.isBefore(DateTime.now()) ||
            widget.initialEntry!.status != EntryStatus.scheduled);

    return AlertDialog(
      title: Text(isEditing ? 'Edit activity' : 'Add activity'),
      content: SizedBox(
        width: 460,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.62,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<EntryType>(
                    initialValue: _type,
                    decoration: const InputDecoration(
                      labelText: 'Activity type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: EntryType.appointment,
                        child: Text('Appointment'),
                      ),
                      DropdownMenuItem(
                        value: EntryType.medication,
                        child: Text('Medication'),
                      ),
                      DropdownMenuItem(
                        value: EntryType.other,
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (type) {
                      if (type != null) setState(() => _type = type);
                    },
                  ),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: switch (_type) {
                        EntryType.medication => 'Medication name',
                        EntryType.appointment => 'Appointment name',
                        EntryType.other => 'Activity name',
                      },
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(formatEntryDate(_when)),
                      ),
                      OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          TimeOfDay.fromDateTime(_when).format(context),
                        ),
                      ),
                    ],
                  ),
                  if (_timeError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _timeError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  if (_type == EntryType.appointment) ...[
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Location'),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: _instructionsController,
                      decoration: const InputDecoration(
                        labelText: 'Instructions',
                      ),
                      validator: _required,
                    ),
                  ],
                  if (_type == EntryType.medication) ...[
                    TextFormField(
                      controller: _dosageController,
                      decoration: const InputDecoration(labelText: 'Dosage'),
                      validator: _required,
                    ),
                    TextFormField(
                      controller: _instructionsController,
                      decoration: const InputDecoration(
                        labelText: 'Administration instructions',
                      ),
                      validator: _required,
                    ),
                  ],
                  if (_type == EntryType.other)
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      validator: _required,
                    ),
                  if (canReviewStatus) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<EntryStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Patient-reported status',
                      ),
                      items: EntryStatus.values
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                          )
                          .toList(),
                      onChanged: (status) {
                        if (status != null) setState(() => _status = status);
                      },
                    ),
                    if (widget.initialEntry!.patientComment.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'Patient comment: ${widget.initialEntry!.patientComment}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required.';
    return null;
  }
}

DateTime _defaultActivityTime(DateTime requested) {
  final now = DateTime.now();
  final proposed = DateTime(
    requested.year,
    requested.month,
    requested.day,
    requested.hour == 0 ? 9 : requested.hour,
    requested.minute,
  );
  if (!proposed.isBefore(now)) return proposed;
  return DateTime(now.year, now.month, now.day, now.hour, now.minute + 5);
}

bool isFutureActivityTime(DateTime when, DateTime now) => when.isAfter(now);

Color entryStatusColor(EntryStatus status) => switch (status) {
  EntryStatus.scheduled => Colors.blueGrey,
  EntryStatus.completed => const Color(0xFF256B36),
  EntryStatus.missed => const Color(0xFFB3261E),
  EntryStatus.issue => const Color(0xFF805900),
};

String formatEntryDate(DateTime date) =>
    '${date.month}/${date.day}/${date.year}';
