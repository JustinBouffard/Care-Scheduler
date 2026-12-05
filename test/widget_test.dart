import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:care_scheduler/core/services/activity_notifications.dart';
import 'package:care_scheduler/core/services/entry_database.dart';
import 'package:care_scheduler/features/doctor/activity_details_dialog.dart';
import 'package:care_scheduler/features/doctor/activity_editor_dialog.dart';
import 'package:care_scheduler/main.dart';
import 'package:care_scheduler/models/entry.dart';
import 'package:care_scheduler/screens/home_screen.dart';
import 'package:care_scheduler/widgets/month_calendar.dart';
import 'package:path/path.dart' as path;

void main() {
  testWidgets('activity details actions fit on a narrow phone screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => ActivityDetailsDialog(
                  entry: Entry(
                    'Appointment',
                    EntryType.appointment,
                    DateTime.now(),
                    status: EntryStatus.missed,
                  ),
                  doctorView: true,
                  backToUpdates: true,
                ),
              ),
              child: const Text('Open details'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();

    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Back to updates'), findsNothing);
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).title,
      isA<SizedBox>(),
    );
    final dialogSurface = find
        .descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Material),
        )
        .first;
    final dialogRect = tester.getRect(dialogSurface);
    final statusRect = tester.getRect(find.byType(Chip));
    expect(dialogRect.right - statusRect.right, closeTo(16, 1));
    expect(find.text('Missed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day activities scroll separately below the calendar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final today = DateUtils.dateOnly(DateTime.now());
    final entries = List.generate(
      12,
      (index) => Entry(
        'Activity $index',
        EntryType.other,
        today.add(Duration(hours: 8 + index)),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomePage(entries: entries)),
      ),
    );
    await tester.pumpAndSettle();

    final calendarPosition = tester.getTopLeft(find.byType(MonthCalendar));
    final scrollbar = find.byKey(const ValueKey('day-activities-scrollbar'));
    expect(scrollbar, findsOneWidget);
    expect(tester.getRect(scrollbar).right, closeTo(360, 1));
    expect(
      tester.widget<Scrollbar>(scrollbar).scrollbarOrientation,
      ScrollbarOrientation.right,
    );
    expect(
      tester
          .widget<ScrollbarTheme>(
            find.ancestor(of: scrollbar, matching: find.byType(ScrollbarTheme)),
          )
          .data
          .crossAxisMargin,
      2,
    );
    expect(find.text('Activity 11'), findsNothing);

    await tester.drag(
      find.byKey(const ValueKey('day-activities-list')),
      const Offset(0, -800),
    );
    await tester.pumpAndSettle();

    expect(find.text('Activity 11'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(MonthCalendar)), calendarPosition);
    expect(tester.takeException(), isNull);
  });

  test('SQLite seeds and persists activities per patient', () async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);

    final seeded = await database.getEntries('eleanor-pena');
    expect(seeded, hasLength(20));
    expect(
      seeded.map((entry) => entry.when).toList(),
      orderedEquals([...seeded.map((entry) => entry.when)]..sort()),
    );

    final added = await database.insertEntry(
      'eleanor-pena',
      Entry(
        'Test activity',
        EntryType.other,
        DateTime.now().add(const Duration(days: 1)),
        description: 'Persisted in SQLite',
      ),
    );
    expect(added.id, isNotNull);
    expect(
      (await database.getEntries('eleanor-pena'))
          .any((entry) => entry.title == 'Test activity'),
      isTrue,
    );
    expect(
      (await database.getEntries('robert-fox'))
          .any((entry) => entry.title == 'Test activity'),
      isFalse,
    );
  });

  test('SQLite edits and deletes activities persist by patient', () async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);

    final original = (await database.getEntries('eleanor-pena')).first;
    final updated = await database.updateEntry(
      'eleanor-pena',
      original.copyWith(title: 'Edited activity'),
    );
    expect(
      (await database.getEntries('eleanor-pena')).any(
        (entry) => entry.id == updated.id && entry.title == 'Edited activity',
      ),
      isTrue,
    );

    await database.deleteEntry('eleanor-pena', updated);
    expect(
      (await database.getEntries('eleanor-pena'))
          .any((entry) => entry.id == updated.id),
      isFalse,
    );
    expect(await database.getEntries('robert-fox'), hasLength(20));
  });

  test(
    'SQLite activity changes survive closing and reopening the database',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'care-scheduler-test-',
      );
      final databasePath = path.join(directory.path, 'activities.db');
      var database = EntryDatabase.forTesting(databasePath: databasePath);
      addTearDown(() async {
        await database.close();
        await directory.delete(recursive: true);
      });

      final inserted = await database.insertEntry(
        'patient-x',
        Entry(
          'Persistent activity',
          EntryType.other,
          DateTime.now().add(const Duration(days: 1)),
          description: 'Stored on disk',
        ),
      );
      await database.close();

      database = EntryDatabase.forTesting(databasePath: databasePath);
      final reopenedEntry = (await database.getEntries('patient-x'))
          .singleWhere((entry) => entry.id == inserted.id);
      expect(reopenedEntry.title, 'Persistent activity');

      await database.updateEntry(
        'patient-x',
        reopenedEntry.copyWith(title: 'Updated persistent activity'),
      );
      await database.close();

      database = EntryDatabase.forTesting(databasePath: databasePath);
      expect(
        (await database.getEntries('patient-x'))
            .singleWhere((entry) => entry.id == inserted.id)
            .title,
        'Updated persistent activity',
      );

      await database.deleteEntry(
        'patient-x',
        reopenedEntry.copyWith(title: 'Updated persistent activity'),
      );
      await database.close();

      database = EntryDatabase.forTesting(databasePath: databasePath);
      expect(
        (await database.getEntries('patient-x'))
            .any((entry) => entry.id == inserted.id),
        isFalse,
      );
    },
  );

  test('new activities cannot be scheduled at or before the current time', () {
    final now = DateTime(2026, 12, 5, 16, 40);
    expect(
      isFutureActivityTime(now.subtract(const Duration(minutes: 1)), now),
      isFalse,
    );
    expect(isFutureActivityTime(now, now), isFalse);
    expect(
      isFutureActivityTime(now.add(const Duration(minutes: 1)), now),
      isTrue,
    );
  });

  testWidgets('patient account opens the main dashboard', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final notifications = _RecordingActivityNotifications();
    await tester.pumpWidget(
      MyApp(database: database, notifications: notifications),
    );

    await tester.enterText(find.byType(TextFormField).first, 'patient.demo');
    await tester.enterText(find.byType(TextFormField).last, 'Patient123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();

    expect(find.text('Patient X'), findsOneWidget);

    await tester.ensureVisible(find.text('Medication').first);
    await tester.tap(find.text('Medication').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report update'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<EntryStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Issue reported').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Dose caused concern');
    await tester.tap(find.text('Save update'));
    await tester.pumpAndSettle();
    final patientEntries = await tester.runAsync(
      () => database.getEntries('patient-x'),
    );
    await _waitForDatabase(tester);
    expect(
      patientEntries!.any(
        (entry) =>
            entry.status == EntryStatus.issue &&
            entry.patientComment == 'Dose caused concern',
      ),
      isTrue,
    );
    expect(notifications.events, contains('doctor-status:Issue reported'));

    await tester.tap(find.byTooltip('Account options'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Open doctor dashboard'), findsNothing);
  });

  testWidgets('doctor opens a patient dashboard with the shared calendar', (
    WidgetTester tester,
  ) async {
    final database = EntryDatabase.forTesting();
    addTearDown(database.close);
    final notifications = _RecordingActivityNotifications();
    await tester.pumpWidget(
      MyApp(database: database, notifications: notifications),
    );

    await tester.tap(find.text('Doctor'));
    await tester.enterText(find.byType(TextFormField).first, 'doctor.demo');
    await tester.enterText(find.byType(TextFormField).last, 'Doctor123!');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();

    expect(find.text('Patients'), findsOneWidget);
    expect(find.text('Eleanor Pena'), findsOneWidget);
    expect(find.text('Robert Fox'), findsOneWidget);

    await tester.tap(find.byTooltip('Add patient'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ava Morgan');
    await tester.enterText(find.byType(TextFormField).at(1), '54');
    await tester.enterText(find.byType(TextFormField).last, 'Mobility support');
    await tester.tap(find.text('Add patient').last);
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();

    final patients = await tester.runAsync(() => database.getPatients());
    expect(patients!.any((patient) => patient.name == 'Ava Morgan'), isTrue);
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ava Morgan'), findsOneWidget);
    await tester.tap(find.text('Ava Morgan'));
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();
    expect(find.text('Ava Morgan'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to patients'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Eleanor Pena'));
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();

    expect(find.text('Eleanor Pena'), findsOneWidget);
    expect(find.text('Patient X'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Account options'), findsNothing);
    expect(find.byTooltip('Add activity'), findsOneWidget);
    expect(find.text('Morning'), findsNothing);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('Issue reported'), findsOneWidget);

    await tester.tap(find.byTooltip('Add activity'));
    await tester.pumpAndSettle();
    expect(find.text('Add activity'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<EntryType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Care call');
    await tester.enterText(find.byType(TextFormField).last, 'Check in');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final savedActivities = await tester.runAsync(
      () => database.getEntries('eleanor-pena'),
    );
    final savedActivity = savedActivities!.singleWhere(
      (entry) => entry.title == 'Care call',
    );
    expect(savedActivity.when.day, DateTime.now().day);
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();
    expect(find.text('Care call'), findsOneWidget);
    expect(notifications.events, contains('patient-added:Care call'));

    await tester.tap(find.byTooltip('Review activity updates'));
    await tester.pumpAndSettle();
    expect(find.text('Past activity updates'), findsOneWidget);
    expect(find.byKey(const ValueKey('activity-updates-list')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollbar),
      ),
      findsNothing,
    );
    expect(find.textContaining('Nurse visit rescheduled.'), findsNothing);
    final rows = await tester.runAsync(
      () => database.getEntries('eleanor-pena'),
    );
    final nurseUpdate = rows!.singleWhere(
      (entry) => entry.patientComment == 'Nurse visit rescheduled.',
    );
    await tester.tap(find.byKey(ValueKey('past-activity-${nurseUpdate.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Nurse visit rescheduled.'), findsOneWidget);
    await tester.tap(find.text('Edit activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Past activity updates'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    final activityList = find.byKey(const ValueKey('day-activities-list'));
    await tester.ensureVisible(activityList);
    await tester.pumpAndSettle();
    await tester.drag(activityList, const Offset(0, 800));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Appointment').first);
    await tester.tap(find.text('Appointment').first);
    await tester.pumpAndSettle();
    expect(find.text('Type'), findsOneWidget);
    expect(
      find.textContaining('I had trouble arranging a ride.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Edit activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Type'), findsOneWidget);
    await tester.tap(find.text('Edit activity'));
    await tester.pumpAndSettle();
    expect(find.text('Edit activity'), findsOneWidget);
    expect(
      find.textContaining('I had trouble arranging a ride.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, 'Follow-up visit');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final editedActivities = await tester.runAsync(
      () => database.getEntries('eleanor-pena'),
    );
    await _waitForDatabase(tester);
    await tester.pumpAndSettle();
    expect(
      editedActivities!.any((entry) => entry.title == 'Follow-up visit'),
      isTrue,
    );
    expect(find.text('Follow-up visit'), findsOneWidget);

    await tester.tap(find.text('Follow-up visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Type'), findsOneWidget);
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final afterDelete = await tester.runAsync(
      () => database.getEntries('eleanor-pena'),
    );
    await _waitForDatabase(tester);
    expect(
      afterDelete!.any((entry) => entry.title == 'Follow-up visit'),
      isFalse,
    );
    expect(notifications.events, contains('deleted:Follow-up visit'));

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

Future<void> _waitForDatabase(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 250)),
  );
  await tester.pump();
}

class _RecordingActivityNotifications implements ActivityNotifications {
  final List<String> events = [];

  @override
  Future<bool> activityAdded(Entry entry) async {
    events.add('patient-added:${entry.title}');
    return true;
  }

  @override
  Future<bool> activityUpdated(Entry previous, Entry updated) async {
    if (previous.status != updated.status) {
      events.add('doctor-status:${updated.status.label}');
    }
    return true;
  }

  @override
  Future<void> activityDeleted(Entry entry) async {
    events.add('deleted:${entry.title}');
  }
}
