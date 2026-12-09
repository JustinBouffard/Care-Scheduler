import 'package:flutter/material.dart';

import '../../core/services/activity_notifications.dart';
import '../../core/services/entry_database.dart';
import '../../models/patient.dart';
import '../../screens/home_screen.dart';
import 'patient_editor_dialog.dart';

const _ink = Color(0xFF242334);
const _muted = Color(0xFF797887);
const _avatarColors = [
  Color(0xFFEDE5FA),
  Color(0xFFE1EFF5),
  Color(0xFFFBEBD8),
  Color(0xFFE8EFE3),
];
const _avatarTextColors = [
  Color(0xFF7654B8),
  Color(0xFF397E96),
  Color(0xFFB67229),
  Color(0xFF5F8055),
];

class DoctorDashboard extends StatefulWidget {
  final VoidCallback? onSignOut;
  final EntryDatabase? database;
  final ActivityNotifications? notifications;

  const DoctorDashboard({
    super.key,
    this.onSignOut,
    this.database,
    this.notifications,
  });

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  late final EntryDatabase _database =
      widget.database ?? EntryDatabase.instance;
  final List<Patient> _patients = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      final patients = await _database.getPatients();
      if (!mounted) return;
      setState(() {
        _patients
          ..clear()
          ..addAll(patients.where((patient) => patient.id != 'patient-x'));
        _isLoading = false;
        _loadError = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _addPatient() async {
    final draft = await showDialog<PatientDraft>(
      context: context,
      builder: (context) => const PatientEditorDialog(),
    );
    if (draft == null || !mounted) return;

    try {
      await _database.insertPatient(draft);
      final patients = await _database.getPatients();
      if (!mounted) return;
      setState(() {
        _patients
          ..clear()
          ..addAll(patients.where((patient) => patient.id != 'patient-x'));
      });
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to add patient: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Patients',
          style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Add patient',
            onPressed: _addPatient,
            icon: const Icon(Icons.person_add_alt_1),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account options',
            onSelected: (_) => widget.onSignOut?.call(),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'signOut', child: Text('Sign out')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load patients.'),
                  Text(_loadError!),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _loadError = null;
                      });
                      _loadPatients();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _patients.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final patient = _patients[index];
                return Card(
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE9E8EF)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: _PatientAvatar(patient: patient, index: index),
                    title: Text(
                      patient.name,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        patient.detail.isEmpty
                            ? '${patient.age} years'
                            : '${patient.age} years · ${patient.detail}',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: _muted,
                      size: 17,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MainShell(
                            database: widget.database,
                            notifications: widget.notifications,
                            patientId: patient.id,
                            patientName: patient.name,
                            doctorPatientView: true,
                            onSignOut: widget.onSignOut,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class _PatientAvatar extends StatelessWidget {
  final Patient patient;
  final int index;

  const _PatientAvatar({required this.patient, required this.index});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: _avatarColors[index % _avatarColors.length],
      child: Text(
        patient.initials,
        style: TextStyle(
          color: _avatarTextColors[index % _avatarTextColors.length],
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
