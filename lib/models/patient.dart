class Patient {
  final String id;
  final String name;
  final int age;
  final String detail;

  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.detail,
  });

  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}

class PatientDraft {
  final String name;
  final int age;
  final String detail;

  const PatientDraft({
    required this.name,
    required this.age,
    required this.detail,
  });
}
