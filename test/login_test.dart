import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:care_scheduler/core/services/demo_auth_service.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/models/account_role.dart';
import 'package:care_scheduler/screens/login_screen.dart';

void main() {
  testWidgets('account actions share a line on a narrow phone', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: DemoAuthService(database: database)),
      ),
    );
    await tester.ensureVisible(find.text('Reset password'));
    await tester.pumpAndSettle();

    final reset = tester.getRect(find.text('Reset password'));
    final separator = tester.getRect(find.text('|'));
    final create = tester.getRect(find.text('Create account'));
    expect(reset.center.dy, closeTo(create.center.dy, 1));
    expect(reset.right, lessThan(separator.left));
    expect(separator.right, lessThan(create.left));
    expect(create.right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });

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

  testWidgets('account creation has a title and back to sign in action', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(authService: DemoAuthService(database: database)),
      ),
    );
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(
      find.text('Doctor accounts are for the demo and are not verified.'),
      findsNothing,
    );
    final back = find.text('Back to Sign In');
    expect(tester.getRect(back).top, lessThan(60));
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('credentials for a different role are rejected', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final loggedInAccounts = <DemoAccount>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: DemoAuthService(database: database),
          onLogin: loggedInAccounts.add,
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
    expect(loggedInAccounts, isEmpty);
  });

  testWidgets('password reset verifies fields and updates the account', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final loggedInAccounts = <DemoAccount>[];
    final authService = DemoAuthService(database: database);
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: authService,
          onLogin: loggedInAccounts.add,
        ),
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
    expect(loggedInAccounts.single.role, AccountRole.patient);
  });

  testWidgets('patient creates an account and signs in to their own profile', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final accounts = <DemoAccount>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: DemoAuthService(database: database),
          onLogin: accounts.add,
        ),
      ),
    );

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'New Patient');
    await tester.enterText(fields.at(1), '35');
    await tester.enterText(fields.at(2), 'new.patient');
    await tester.enterText(fields.at(3), 'Password123!');
    await tester.enterText(fields.at(4), 'Different123!');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(4), 'Password123!');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await _waitForAuth(tester, 'Creating account...');
    expect(find.text('Sign In'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'new.patient');
    await tester.enterText(find.byType(TextFormField).last, 'Password123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await _waitForAuth(tester, 'Signing in...');
    expect(accounts.single.role, AccountRole.patient);
    expect(accounts.single.patient?.name, 'New Patient');
    expect(accounts.single.patient?.id, isNot('patient-x'));
  });

  testWidgets('doctor can register and sign in', (WidgetTester tester) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final accounts = <DemoAccount>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: DemoAuthService(database: database),
          onLogin: accounts.add,
        ),
      ),
    );

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<AccountRole>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doctor').last);
    await tester.pumpAndSettle();
    expect(find.text('Full name'), findsNothing);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'new.doctor');
    await tester.enterText(fields.at(1), 'DoctorPass123!');
    await tester.enterText(fields.at(2), 'DoctorPass123!');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await _waitForAuth(tester, 'Creating account...');
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Doctor'));
    await tester.enterText(find.byType(TextFormField).first, 'new.doctor');
    await tester.enterText(find.byType(TextFormField).last, 'DoctorPass123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await _waitForAuth(tester, 'Signing in...');
    expect(accounts.single.role, AccountRole.doctor);
    expect(accounts.single.patient, isNull);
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
