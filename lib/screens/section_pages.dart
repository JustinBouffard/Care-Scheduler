import 'package:flutter/material.dart';

import '../features/doctor/activity_editor_dialog.dart' show entryStatusColor;
import '../models/entry.dart';

// Shared look for the Appointments and Medications pages (Serena's design).
const _cardTint = Color(0xFFFCF5FD);
const _selectedTint = Color(0xFFF7EAFB);
const _cardBorder = Color(0xFFE3D3E8);
const _avatarTint = Color(0xFFE9DDFB);
const _avatarText = Color(0xFF5B3C8C);
const _muted = Color(0xFF8A8F98);

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _shortMonthNames = [
  'Jan.',
  'Feb.',
  'Mar.',
  'Apr.',
  'May',
  'Jun.',
  'Jul.',
  'Aug.',
  'Sep.',
  'Oct.',
  'Nov.',
  'Dec.',
];

String _ordinal(int day) {
  if (day >= 11 && day <= 13) return 'th';
  return switch (day % 10) {
    1 => 'st',
    2 => 'nd',
    3 => 'rd',
    _ => 'th',
  };
}

/// "Monday, November 16th"
String formatLongDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} '
    '${date.day}${_ordinal(date.day)}';

/// "Nov. 26 2026"
String formatShortDate(DateTime date) =>
    '${_shortMonthNames[date.month - 1]} ${date.day} ${date.year}';

/// Start of the week containing [date], with Sunday first to match the
/// calendar on the Home page.
DateTime startOfWeek(DateTime date) {
  final day = DateUtils.dateOnly(date);
  return day.subtract(Duration(days: day.weekday % 7));
}

bool _sameEntry(Entry a, Entry b) =>
    a.id != null && b.id != null ? a.id == b.id : identical(a, b);

String _initial(String title) =>
    title.trim().isEmpty ? '?' : title.trim()[0].toUpperCase();

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(height: 2, color: const Color(0xFFEDEEF0)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(width: 104, height: 2, color: Colors.black87),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final EntryStatus status;

  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    final color = entryStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  final String message;

  const _EmptyMessage(this.message);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(message, style: const TextStyle(color: Colors.black54)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Appointments
// ---------------------------------------------------------------------------

/// "This Week" cards with the full appointment details, then an "Upcoming"
/// list and an "Earlier" list. Tapping any appointment opens the same
/// details dialog as the Home page (report update / edit / delete).
class AppointmentsPage extends StatelessWidget {
  final List<Entry> entries;
  final ValueChanged<Entry>? onEntryTap;

  /// Used for "this week"; defaults to now. Lets tests use a fixed date.
  final DateTime? today;

  const AppointmentsPage({
    super.key,
    required this.entries,
    this.onEntryTap,
    this.today,
  });

  @override
  Widget build(BuildContext context) {
    final weekStart = startOfWeek(today ?? DateTime.now());
    final weekEnd = weekStart.add(const Duration(days: 7));
    final appointments =
        entries.where((entry) => entry.type == EntryType.appointment).toList()
          ..sort((a, b) => a.when.compareTo(b.when));

    final thisWeek = appointments
        .where((e) => !e.when.isBefore(weekStart) && e.when.isBefore(weekEnd))
        .toList();
    final upcoming = appointments
        .where((e) => !e.when.isBefore(weekEnd))
        .toList();
    final earlier = appointments
        .where((e) => e.when.isBefore(weekStart))
        .toList()
        .reversed
        .toList();

    return ListView(
      key: const ValueKey('appointments-page'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        const _SectionHeader('This Week'),
        if (thisWeek.isEmpty)
          const _EmptyMessage('No appointments this week.')
        else
          for (final entry in thisWeek)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppointmentCard(
                entry: entry,
                onTap: () => onEntryTap?.call(entry),
              ),
            ),
        const SizedBox(height: 8),
        const _SectionHeader('Upcoming'),
        if (upcoming.isEmpty)
          const _EmptyMessage('No upcoming appointments.')
        else
          for (final entry in upcoming)
            _AppointmentRow(
              entry: entry,
              onTap: () => onEntryTap?.call(entry),
            ),
        if (earlier.isNotEmpty) ...[
          const SizedBox(height: 8),
          const _SectionHeader('Earlier'),
          for (final entry in earlier)
            _AppointmentRow(
              entry: entry,
              onTap: () => onEntryTap?.call(entry),
            ),
        ],
      ],
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onTap;

  const AppointmentCard({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(color: _muted, fontSize: 13);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFD5D8DC)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: InkWell(
        key: ValueKey('appointment-card-${entry.id ?? entry.title}'),
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _muted),
                ],
              ),
              const Divider(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${formatLongDate(entry.when)}\n${entry.time}',
                  textAlign: TextAlign.right,
                  style: labelStyle,
                ),
              ),
              const SizedBox(height: 8),
              if (entry.description.isNotEmpty) ...[
                Text(entry.description),
                const SizedBox(height: 6),
              ],
              if (entry.instructions.isNotEmpty) ...[
                const Text('Important information', style: labelStyle),
                Text(entry.instructions),
                const SizedBox(height: 6),
              ],
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18, color: _muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      entry.location.isEmpty
                          ? 'No location given'
                          : entry.location,
                      style: entry.location.isEmpty ? labelStyle : null,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Personal Notes',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  _StatusChip(entry.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                entry.patientComment.isEmpty
                    ? 'No notes yet.'
                    : entry.patientComment,
                style: entry.patientComment.isEmpty ? labelStyle : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onTap;

  const _AppointmentRow({required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          onTap: onTap,
          leading: CircleAvatar(
            radius: 16,
            backgroundColor: _avatarTint,
            child: Text(
              _initial(entry.title),
              style: const TextStyle(color: _avatarText, fontSize: 14),
            ),
          ),
          title: Text(
            entry.location.isEmpty
                ? entry.title
                : '${entry.title} - ${entry.location}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14),
          ),
          trailing: Text(
            formatShortDate(entry.when),
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Medications
// ---------------------------------------------------------------------------

/// A list of medication doses. Tapping "Detail" opens an expanded card under
/// the list with the dosage, instructions, status and patient notes.
class MedicationsPage extends StatefulWidget {
  final List<Entry> entries;
  final bool doctorView;
  final ValueChanged<Entry>? onEntryTap;

  /// Splits "Today and upcoming" from "Earlier"; defaults to now.
  final DateTime? today;

  const MedicationsPage({
    super.key,
    required this.entries,
    this.doctorView = false,
    this.onEntryTap,
    this.today,
  });

  @override
  State<MedicationsPage> createState() => _MedicationsPageState();
}

class _MedicationsPageState extends State<MedicationsPage> {
  Entry? _selected;

  /// Keeps the open card in step with the saved data: after an edit it shows
  /// the new values, and after a delete it closes.
  Entry? get _currentSelection {
    final selected = _selected;
    if (selected == null) return null;
    for (final entry in widget.entries) {
      if (_sameEntry(entry, selected)) return entry;
    }
    return null;
  }

  void _toggle(Entry entry) {
    setState(() {
      final current = _currentSelection;
      _selected = current != null && _sameEntry(current, entry) ? null : entry;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayStart = DateUtils.dateOnly(widget.today ?? DateTime.now());
    final medications =
        widget.entries
            .where((entry) => entry.type == EntryType.medication)
            .toList()
          ..sort((a, b) => a.when.compareTo(b.when));
    final upcoming = medications
        .where((e) => !e.when.isBefore(todayStart))
        .toList();
    final earlier = medications
        .where((e) => e.when.isBefore(todayStart))
        .toList()
        .reversed
        .toList();
    final selected = _currentSelection;

    return Column(
      children: [
        Expanded(
          child: medications.isEmpty
              ? const _EmptyMessage('No medications scheduled.')
              : ListView(
                  key: const ValueKey('medications-list'),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  children: [
                    const _SectionHeader('Today and upcoming'),
                    if (upcoming.isEmpty)
                      const _EmptyMessage('No upcoming doses.'),
                    for (final entry in upcoming) _row(entry, selected),
                    if (earlier.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const _SectionHeader('Earlier'),
                      for (final entry in earlier) _row(entry, selected),
                    ],
                  ],
                ),
        ),
        if (selected != null)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.45,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: MedicationDetailCard(
                entry: selected,
                doctorView: widget.doctorView,
                onCollapse: () => setState(() => _selected = null),
                onOpen: () => widget.onEntryTap?.call(selected),
              ),
            ),
          ),
      ],
    );
  }

  Widget _row(Entry entry, Entry? selected) {
    final isSelected = selected != null && _sameEntry(entry, selected);
    final subtitle = [
      if (entry.dosage.isNotEmpty) entry.dosage,
      '${formatShortDate(entry.when)} · ${entry.time}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected ? _selectedTint : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: ListTile(
          key: ValueKey('medication-row-${entry.id ?? entry.when}'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          onTap: () => _toggle(entry),
          title: Text(entry.title),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (entry.status != EntryStatus.scheduled) ...[
                Icon(
                  Icons.circle,
                  size: 10,
                  color: entryStatusColor(entry.status),
                ),
                const SizedBox(width: 8),
              ],
              const Text('Detail', style: TextStyle(color: _muted)),
              const Icon(Icons.chevron_right, color: _muted),
            ],
          ),
        ),
      ),
    );
  }
}

class MedicationDetailCard extends StatelessWidget {
  final Entry entry;
  final bool doctorView;
  final VoidCallback onCollapse;
  final VoidCallback onOpen;

  const MedicationDetailCard({
    super.key,
    required this.entry,
    required this.doctorView,
    required this.onCollapse,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('medication-detail-card'),
      decoration: BoxDecoration(
        color: _cardTint,
        border: Border.all(color: _cardBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: _avatarTint,
                child: Text(
                  _initial(entry.title),
                  style: const TextStyle(color: _avatarText),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.dosage.isEmpty ? 'No dosage given' : entry.dosage,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Collapse details',
                onPressed: onCollapse,
                icon: const Icon(Icons.close_fullscreen),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(right: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    'When',
                    '${formatLongDate(entry.when)} · ${entry.time}',
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 104,
                          child: Text('Status', style: TextStyle(color: _muted)),
                        ),
                        _StatusChip(entry.status),
                      ],
                    ),
                  ),
                  if (entry.instructions.isNotEmpty)
                    _DetailRow('Instructions', entry.instructions),
                  if (entry.description.isNotEmpty)
                    _DetailRow('Description', entry.description),
                  _DetailRow(
                    'Patient notes',
                    entry.patientComment.isEmpty
                        ? 'No notes yet.'
                        : entry.patientComment,
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: onOpen,
              child: Text(doctorView ? 'Edit or delete' : 'Report update'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: const TextStyle(color: _muted)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
