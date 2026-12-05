import '../models/entry.dart';

Entry _med(int day, int h, [int m = 0]) => Entry(
  'Medication',
  EntryType.medication,
  _sampleDate(day, h, m),
  dosage: '1 tablet',
  instructions: 'Take with water',
);
Entry _appt(int day, int h, [int m = 0]) => Entry(
  'Appointment',
  EntryType.appointment,
  _sampleDate(day, h, m),
  location: 'Care clinic',
  instructions: 'Bring your medication list',
);
Entry _other(int day, int h, [int m = 0]) => Entry(
  'Nurse Visit',
  EntryType.other,
  _sampleDate(day, h, m),
  description: 'Weekly nurse visit',
);

DateTime _sampleDate(int day, int hour, int minute) {
  final today = DateTime.now();
  return DateTime(today.year, today.month, today.day + day - 12, hour, minute);
}

List<Entry> createSampleEntries() => [
  _med(12, 8).copyWith(status: EntryStatus.completed),
  _appt(12, 9).copyWith(
    status: EntryStatus.missed,
    patientComment: 'I had trouble arranging a ride.',
  ),
  _other(12, 10).copyWith(
    status: EntryStatus.issue,
    patientComment: 'The visit had to be rescheduled.',
  ),
  _med(12, 13).copyWith(status: EntryStatus.completed),
  _med(12, 20).copyWith(status: EntryStatus.completed),
  _med(13, 8),
  _appt(13, 15, 30),
  _other(14, 9),
  _med(14, 20),
  _appt(16, 11),
  _med(16, 8),
  _med(16, 13),
  _med(16, 21),
  _appt(18, 14),
  _med(18, 8),
  _other(20, 18),
  _med(23, 8),
  _appt(23, 10, 30),
  _med(25, 8),
  _other(25, 16).copyWith(
    status: EntryStatus.issue,
    patientComment: 'Nurse visit rescheduled.',
  ),
];
