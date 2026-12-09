import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../models/entry.dart';

abstract interface class ActivityNotifications {
  Future<bool> activityAdded(Entry entry);
  Future<bool> activityUpdated(Entry previous, Entry updated);
  Future<void> activityDeleted(Entry entry);
}

class LocalActivityNotifications implements ActivityNotifications {
  LocalActivityNotifications._({this.enabled = true});

  static final LocalActivityNotifications instance =
      LocalActivityNotifications._();

  factory LocalActivityNotifications.forTesting() =>
      LocalActivityNotifications._(enabled: false);

  static const _channelId = 'activity_reminders';
  static const _channelName = 'Activity reminders';
  static const _eventIdOffset = 1000000000;

  final bool enabled;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<int> _notificationTapController =
      StreamController<int>.broadcast();
  bool _initialized = false;
  bool _pendingActivityHandled = false;
  bool _permissionGranted = true;
  int? _pendingActivityId;

  Stream<int> get activityNotificationTaps => _notificationTapController.stream;

  int? takePendingActivityId() {
    if (_pendingActivityHandled) return null;
    _pendingActivityHandled = true;
    final id = _pendingActivityId;
    _pendingActivityId = null;
    return id;
  }

  /// Clears any pending activity ID without returning it.
  /// This should be called when discarding pending notifications.
  void clearPendingActivityId() {
    _pendingActivityId = null;
  }

  void emitActivityNotificationTap(int activityId) {
    _notificationTapController.add(activityId);
  }

  Future<void> initialize() => _initialize().then((_) {});

  @override
  Future<bool> activityAdded(Entry entry) async {
    if (!enabled || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final permissionGranted = await _initialize();
    final id = _requireId(entry);
    await _plugin.show(
      id: _eventId(id),
      title: 'New activity added',
      body: '${entry.title} was added to the patient schedule.',
      notificationDetails: _notificationDetails,
      payload: id.toString(),
    );
    await _scheduleReminder(entry);
    return permissionGranted;
  }

  @override
  Future<bool> activityUpdated(Entry previous, Entry updated) async {
    if (!enabled || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final permissionGranted = await _initialize();
    final id = _requireId(updated);
    await _plugin.cancel(id: id);
    await _plugin.cancel(id: _eventId(id));

    if (previous.status != updated.status) {
      await _plugin.show(
        id: _eventId(id),
        title: 'Activity status updated',
        body: '${updated.title} was marked ${updated.status.label}.',
        notificationDetails: _notificationDetails,
        payload: id.toString(),
      );
    }
    await _scheduleReminder(updated);
    return permissionGranted;
  }

  @override
  Future<void> activityDeleted(Entry entry) async {
    if (!enabled || defaultTargetPlatform != TargetPlatform.android) return;
    await _initialize();
    final id = _requireId(entry);
    await _plugin.cancel(id: id);
    await _plugin.cancel(id: _eventId(id));
  }

  Future<bool> _initialize() async {
    if (_initialized) return _permissionGranted;

    timezone_data.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    timezone.setLocalLocation(timezone.getLocation(localTimezone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null) return;
        final id = int.tryParse(payload);
        if (id != null) emitActivityNotificationTap(id);
      },
    );
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final payload = launchDetails!.notificationResponse?.payload;
      final id = payload == null ? null : int.tryParse(payload);
      if (id != null) {
        _pendingActivityId = id;
        _pendingActivityHandled = false;
      }
    }
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    _permissionGranted =
        await androidPlugin?.requestNotificationsPermission() ?? true;
    _initialized = true;
    return _permissionGranted;
  }

  Future<void> _scheduleReminder(Entry entry) async {
    if (entry.status != EntryStatus.scheduled ||
        !entry.when.isAfter(DateTime.now())) {
      return;
    }

    await _plugin.zonedSchedule(
      id: _requireId(entry),
      title: 'Upcoming activity',
      body: entry.title,
      scheduledDate: timezone.TZDateTime.from(entry.when, timezone.local),
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: _requireId(entry).toString(),
    );
  }

  int _requireId(Entry entry) {
    final id = entry.id;
    if (id == null) {
      throw StateError(
        'Cannot notify about an activity without its database id.',
      );
    }
    return id;
  }

  int _eventId(int activityId) => activityId + _eventIdOffset;

  NotificationDetails get _notificationDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Notifications for care activities and reminders.',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );
}
