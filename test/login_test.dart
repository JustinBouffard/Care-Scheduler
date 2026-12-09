import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:care_scheduler/core/services/demo_auth_service.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/models/account_role.dart';
import 'package:care_scheduler/screens/login_screen.dart';

void main() {
  testWidgets('sign-in requires both username and password', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: DemoAuthService(database: database)),
      ),
    );

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your username.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('credentials for a different role are rejected', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final loggedInRoles = <AccountRole>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: DemoAuthService(database: database),
          onLogin: loggedInRoles.add,
        ),
      ),
    );

    await tester.tap(find.text('Doctor'));
    await tester.enterText(find.byType(TextFormField).first, 'patient.demo');
    await tester.enterText(find.byType(TextFormField).last, 'Patient123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await _waitForAuth(tester, 'Signing in...');
    expect(find.text('Incorrect username, password, or role.'), findsOneWidget);
    expect(loggedInRoles, isEmpty);
  });

  testWidgets('password reset verifies fields and updates the account', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final loggedInRoles = <AccountRole>[];
    final authService = DemoAuthService(database: database);
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: authService, onLogin: loggedInRoles.add),
      ),
    );

    await tester.ensureVisible(find.text('Reset password'));
    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);

    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your username.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'patient.demo');
    await tester.enterText(fields.at(1), 'Patient123!');
    await tester.enterText(fields.at(2), 'NewPatient123!');
    await tester.enterText(fields.at(3), 'DoesNotMatch!');
    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(3), 'NewPatient123!');
    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await _waitForAuth(tester, 'Changing password...');
    expect(find.text('Sign In'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'patient.demo');
    await tester.enterText(find.byType(TextFormField).last, 'NewPatient123!');
    await tester.tap(find.text('Sign In'));
    await _waitForAuth(tester, 'Signing in...');
    expect(loggedInRoles, [AccountRole.patient]);
  });
}

Future<void> _waitForAuth(WidgetTester tester, String loadingLabel) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    await tester.pump(const Duration(milliseconds: 5));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    if (find.text(loadingLabel).evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 500));
      return;
    }
  }
  fail('Timed out waiting for $loadingLabel to finish.');
}
