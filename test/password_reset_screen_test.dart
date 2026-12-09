import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:care_scheduler/core/services/demo_auth_service.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/screens/login_screen.dart';
import 'package:care_scheduler/screens/password_reset_screen.dart';

void main() {
  testWidgets(
    'password reset screen fills the viewport with back action top-left',
    (WidgetTester tester) async {
      final database = EntryDatabase.forTesting();
      addTearDown(database.close);
      tester.view.physicalSize = const Size(360, 800);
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
      await tester.tap(find.text('Reset password'));
      await tester.pumpAndSettle();

      final recoveryScaffold = find.descendant(
        of: find.byType(PasswordResetScreen),
        matching: find.byType(Scaffold),
      );
      expect(tester.getSize(recoveryScaffold), const Size(360, 800));

      final backButton = find.ancestor(
        of: find.text('Back to Sign In'),
        matching: find.byType(TextButton),
      );
      final backButtonRect = tester.getRect(backButton);
      expect(backButtonRect.left, lessThan(32));
      expect(backButtonRect.top, lessThan(60));

      await tester.tap(find.text('Back to Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Sign In'), findsOneWidget);
    },
  );

  testWidgets('password reset form remains scrollable on a short screen', (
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
        home: PasswordResetScreen(
          authService: DemoAuthService(database: database),
        ),
      ),
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();

    expect(find.text('Change password'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
