enum EntryType { medication, appointment, other }

enum EntryStatus { scheduled, completed, missed, issue }

extension EntryStatusLabel on EntryStatus {
  String get label => switch (this) {
    EntryStatus.scheduled => 'Awaiting update',
    EntryStatus.completed => 'Completed',
    EntryStatus.missed => 'Missed',
    EntryStatus.issue => 'Issue reported',
  };
}

class Entry {
  final int? id;
  final String title;
  final EntryType type;
  final DateTime when;
  final String location;
  final String dosage;
  final String instructions;
  final String description;
  final EntryStatus status;
  final String patientComment;

  const Entry(
    this.title,
    this.type,
    this.when, {
    this.id,
    this.location = '',
    this.dosage = '',
    this.instructions = '',
    this.description = '',
    this.status = EntryStatus.scheduled,
    this.patientComment = '',
  });

  String get time {
    final hour = when.hour % 12 == 0 ? 12 : when.hour % 12;
    final minute = when.minute.toString().padLeft(2, '0');
    final period = when.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Entry copyWith({
    int? id,
    String? title,
    EntryType? type,
    DateTime? when,
    String? location,
    String? dosage,
    String? instructions,
    String? description,
    EntryStatus? status,
    String? patientComment,
  }) {
    return Entry(
      title ?? this.title,
      type ?? this.type,
      when ?? this.when,
      id: id ?? this.id,
      location: location ?? this.location,
      dosage: dosage ?? this.dosage,
      instructions: instructions ?? this.instructions,
      description: description ?? this.description,
      status: status ?? this.status,
      patientComment: patientComment ?? this.patientComment,
    );
  }
}
