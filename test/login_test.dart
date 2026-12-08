import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:care_scheduler/models/account_role.dart';
import 'package:care_scheduler/screens/login_screen.dart';

void main() {
  testWidgets('sign-in requires both username and password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your username.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('credentials for a different role are rejected', (
    WidgetTester tester,
  ) async {
    final loggedInRoles = <AccountRole>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(onLogin: loggedInRoles.add),
      ),
    );

    await tester.tap(find.text('Doctor'));
    await tester.enterText(find.byType(TextFormField).first, 'patient.demo');
    await tester.enterText(find.byType(TextFormField).last, 'Patient123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(
      find.text('Incorrect username, password, or role.'),
      findsOneWidget,
    );
    expect(loggedInRoles, isEmpty);
  });

  testWidgets('password recovery requires a username before continuing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your username.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'patient.demo');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(
      find.text('Password recovery will be handled by your organization.'),
      findsOneWidget,
    );
  });
}
