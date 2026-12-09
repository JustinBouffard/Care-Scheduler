import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

import 'package:care_scheduler/core/services/demo_auth_service.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/models/account_role.dart';

void main() {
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
        await authService.authenticate(
          username: 'patient.demo',
          password: 'NewPatient123!',
        ),
        AccountRole.patient,
      );
    },
  );
}
