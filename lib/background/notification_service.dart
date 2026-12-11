import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Thin wrapper around the local-notification plugin.
class NotificationService {
  NotificationService(this._plugin);

  /// The repeating daily reminder and the one-off test use separate ids.
  /// Sharing one id made the test replace the pending daily schedule.
  static const int _dailyReminderId = 1001;
  static const int _testReminderId = 1002;
  static const String _reminderTitle = 'Time to lock in NICER';
  static const String _reminderBody = '';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _localTimeZoneReady = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (Platform.isIOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (Platform.isMacOS) {
      final macos = _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();
      return await macos?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  /// Schedules the reminder as a repeating calendar notification.
  ///
  /// This is the iOS delivery path. A BGAppRefreshTask is opportunistic and
  /// cannot promise a wall-clock time, so iOS uses the notification centre's
  /// own calendar trigger instead. Android keeps Workmanager.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await initialize();
    await _ensureLocalTimeZone();

    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: _reminderTitle,
      body: _reminderBody,
      scheduledDate: next,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await initialize();
    await _plugin.cancel(id: _dailyReminderId);
  }

  /// Shows the test notification immediately.
  ///
  /// The id is different from the daily reminder, and any previous test is
  /// cancelled first, so repeated taps during a demo present a fresh banner
  /// without touching the repeating schedule.
  Future<void> showReminder() async {
    await initialize();
    await _plugin.cancel(id: _testReminderId);
    await _plugin.show(
      id: _testReminderId,
      title: _reminderTitle,
      body: _reminderBody,
      notificationDetails: _details,
    );
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      'caliplan_daily_reminder',
      'Daily reminder',
      channelDescription: 'A daily nudge to train with CaliPlan.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    // Be explicit: the test is tapped while the app is in the foreground, and
    // iOS only presents it if the delegate returns these options.
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
    ),
    macOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
    ),
  );

  /// `zonedSchedule` needs the device's IANA zone, not UTC (the timezone
  /// package default). Load it once per process.
  Future<void> _ensureLocalTimeZone() async {
    if (_localTimeZoneReady) {
      return;
    }
    tz_data.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(local.identifier));
    _localTimeZoneReady = true;
  }
}
