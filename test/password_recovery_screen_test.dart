import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:care_scheduler/screens/login_screen.dart';
import 'package:care_scheduler/screens/password_recovery_screen.dart';

void main() {
  testWidgets('recovery screen fills the viewport with back action top-left', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    final recoveryScaffold = find.descendant(
      of: find.byType(PasswordRecoveryScreen),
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
  });

  testWidgets('recovery form remains scrollable on a short screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MaterialApp(home: PasswordRecoveryScreen()));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
