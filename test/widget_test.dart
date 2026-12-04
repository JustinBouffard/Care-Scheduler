import 'package:flutter_test/flutter_test.dart';

import 'package:care_scheduler/main.dart';

void main() {
  testWidgets('caregiver opens the main dashboard without credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Patient X'), findsOneWidget);

    await tester.tap(find.byTooltip('Account options'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Open doctor dashboard'), findsNothing);
  });

  testWidgets('doctor opens a patient dashboard with the shared calendar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Doctor'));
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Patients'), findsOneWidget);
    expect(find.text('Eleanor Pena'), findsOneWidget);
    expect(find.text('Robert Fox'), findsOneWidget);

    await tester.tap(find.text('Eleanor Pena'));
    await tester.pumpAndSettle();

    expect(find.text('Eleanor Pena'), findsOneWidget);
    expect(find.text('Patient X'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Account options'), findsNothing);
    expect(find.byTooltip('Add activity'), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);

    await tester.tap(find.byTooltip('Add activity'));
    await tester.pumpAndSettle();
    expect(
      find.text('Adding activities will be available soon.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back to patients'));
    await tester.pumpAndSettle();
    expect(find.text('Patients'), findsOneWidget);

    await tester.tap(find.byTooltip('Account options'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Main dashboard'), findsNothing);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });
}
