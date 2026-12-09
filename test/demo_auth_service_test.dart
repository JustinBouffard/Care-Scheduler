import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:care_scheduler/core/services/demo_auth_service.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/models/account_role.dart';
import 'package:care_scheduler/models/patient.dart';

void main() {
  test(
    'registered accounts persist and patients have separate profiles',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'care_scheduler_registration_test_',
      );
      final databasePath = path.join(directory.path, 'registration.db');
      var database = EntryDatabase.forTesting(databasePath: databasePath);
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      var auth = DemoAuthService(database: database);
      expect(
        await auth.createAccount(
          username: 'Alice',
          password: 'Password123!',
          role: AccountRole.patient,
          patient: const PatientDraft(
            name: 'Alice Example',
            age: 30,
            detail: '',
          ),
        ),
        isTrue,
      );
      expect(
        await auth.createAccount(
          username: 'ALICE',
          password: 'Another123!',
          role: AccountRole.doctor,
        ),
        isFalse,
      );
      expect(
        await auth.createAccount(
          username: 'patient.demo',
          password: 'Another123!',
          role: AccountRole.doctor,
        ),
        isFalse,
      );
      expect(
        await auth.createAccount(
          username: 'doctor.new',
          password: 'DoctorPass123!',
          role: AccountRole.doctor,
        ),
        isTrue,
      );
      await database.close();
      database = EntryDatabase.forTesting(databasePath: databasePath);
      auth = DemoAuthService(database: database);

      final patient = await auth.authenticate(
        username: 'alice',
        password: 'Password123!',
      );
      expect(patient?.role, AccountRole.patient);
      expect(patient?.patient?.name, 'Alice Example');
      expect(patient?.patient?.id, isNot('patient-x'));
      expect(await database.getEntries(patient!.patient!.id), isEmpty);
      expect(
        (await database.getPatients()).map((item) => item.id),
        contains(patient.patient!.id),
      );
      expect(
        (await auth.authenticate(
          username: 'doctor.new',
          password: 'DoctorPass123!',
        ))?.role,
        AccountRole.doctor,
      );
      expect(
        await auth.authenticate(username: 'alice', password: 'Another123!'),
        isNull,
      );
      expect(
        await auth.changePassword(
          username: 'alice',
          currentPassword: 'Password123!',
          newPassword: 'NewPassword123!',
        ),
        isTrue,
      );
      expect(
        (await auth.authenticate(
          username: 'alice',
          password: 'NewPassword123!',
        ))?.patient?.id,
        patient.patient!.id,
      );
    },
  );

  test('version 3 database upgrades without losing existing data', () async {
    final directory = await Directory.systemTemp.createTemp(
      'care_scheduler_migration_test_',
    );
    final databasePath = path.join(directory.path, 'migration.db');
    sqfliteFfiInit();
    final oldDatabase = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE patients (id TEXT PRIMARY KEY, name TEXT NOT NULL, '
            'age INTEGER NOT NULL, detail TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE demo_credentials (username TEXT PRIMARY KEY COLLATE '
            'NOCASE, role TEXT NOT NULL, password_salt TEXT NOT NULL, '
            'password_hash TEXT NOT NULL)',
          );
          await db.insert('patients', {
            'id': 'patient-x',
            'name': 'Patient X',
            'age': 0,
            'detail': '',
          });
          await db.insert('demo_credentials', {
            'username': 'patient.demo',
            'role': 'patient',
            'password_salt': 'old-salt',
            'password_hash': 'old-hash',
          });
        },
      ),
    );
    await oldDatabase.close();
    final database = EntryDatabase.forTesting(databasePath: databasePath);
    addTearDown(() async {
      await database.close();
      await directory.delete(recursive: true);
    });

    final credential = await database.getDemoCredential('patient.demo');
    expect(credential?.passwordHash, 'old-hash');
    expect(credential?.patientId, isNull);
    expect((await database.getPatient('patient-x'))?.name, 'Patient X');
  });

  test(
    'password changes verify the current password and persist in SQLite',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'care_scheduler_auth_test_',
      );
      final databasePath = path.join(directory.path, 'auth_test.db');
      var database = EntryDatabase.forTesting(databasePath: databasePath);
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      var authService = DemoAuthService(database: database);
      expect(
        await authService.changePassword(
          username: 'patient.demo',
          currentPassword: 'wrong-password',
          newPassword: 'NewPatient123!',
        ),
        isFalse,
      );
      expect(
        await authService.changePassword(
          username: 'patient.demo',
          currentPassword: 'Patient123!',
          newPassword: 'NewPatient123!',
        ),
        isTrue,
      );
      expect(
        await authService.authenticate(
          username: 'patient.demo',
          password: 'Patient123!',
        ),
        isNull,
      );

      await database.close();
      database = EntryDatabase.forTesting(databasePath: databasePath);
      authService = DemoAuthService(database: database);
      expect(
        (await authService.authenticate(
          username: 'patient.demo',
          password: 'NewPatient123!',
        ))?.role,
        AccountRole.patient,
      );
    },
  );
}
