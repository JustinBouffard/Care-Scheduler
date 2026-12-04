import 'package:flutter/material.dart';

import '../../screens/home_screen.dart';

const _ink = Color(0xFF242334);
const _muted = Color(0xFF797887);

class DoctorDashboard extends StatelessWidget {
  final VoidCallback? onSignOut;

  const DoctorDashboard({super.key, this.onSignOut});

  static const _patients = [
    _Patient(
      name: 'Eleanor Pena',
      initials: 'EP',
      age: 72,
      detail: 'Hypertension · Type 2 diabetes',
      color: Color(0xFFEDE5FA),
      initialsColor: Color(0xFF7654B8),
    ),
    _Patient(
      name: 'Robert Fox',
      initials: 'RF',
      age: 68,
      detail: 'Osteoarthritis · Mobility support',
      color: Color(0xFFE1EFF5),
      initialsColor: Color(0xFF397E96),
    ),
    _Patient(
      name: 'Esther Howard',
      initials: 'EH',
      age: 81,
      detail: 'Heart condition · Medication support',
      color: Color(0xFFFBEBD8),
      initialsColor: Color(0xFFB67229),
    ),
    _Patient(
      name: 'Albert Flores',
      initials: 'AF',
      age: 76,
      detail: 'Recovery care · Weekly nurse visit',
      color: Color(0xFFE8EFE3),
      initialsColor: Color(0xFF5F8055),
    ),
  ];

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
          PopupMenuButton<String>(
            tooltip: 'Account options',
            onSelected: (_) => onSignOut?.call(),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'signOut', child: Text('Sign out')),
            ],
          ),
        ],
      ),
      body: ListView.separated(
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
              leading: _PatientAvatar(patient: patient),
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
                  '${patient.age} years · ${patient.detail}',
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
                      patientName: patient.name,
                      doctorPatientView: true,
                      onSignOut: onSignOut,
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
  final _Patient patient;

  const _PatientAvatar({required this.patient});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: patient.color,
      child: Text(
        patient.initials,
        style: TextStyle(
          color: patient.initialsColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Patient {
  final String name;
  final String initials;
  final int age;
  final String detail;
  final Color color;
  final Color initialsColor;

  const _Patient({
    required this.name,
    required this.initials,
    required this.age,
    required this.detail,
    required this.color,
    required this.initialsColor,
  });
}
