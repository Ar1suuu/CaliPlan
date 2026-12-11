import 'dart:io';

import 'package:workmanager/workmanager.dart';

import '../domain/reminder_settings.dart';
import 'notification_service.dart';
import 'reminder_worker.dart';

/// Schedules the daily reminder.
///
/// Android uses Workmanager. iOS uses a repeating calendar notification
/// instead: a `BGAppRefreshTask` is opportunistic and manual device testing
/// showed it could not promise the chosen wall-clock time. The preference is
/// still saved on platforms without background delivery.
class ReminderScheduler {
  ReminderScheduler({required this.notifications});

  final NotificationService notifications;
  bool _initialized = false;

  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  Future<bool> enable(ReminderSettings settings) async {
    if (!isSupported) {
      return true;
    }

    final granted = await notifications.requestPermission();
    if (!granted) {
      return false;
    }

    if (Platform.isIOS) {
      await notifications.scheduleDailyReminder(
        hour: settings.time.hour,
        minute: settings.time.minute,
      );
      return true;
    }

    await _ensureInitialized();
    final now = DateTime.now();
    var next = DateTime(
      now.year,
      now.month,
      now.day,
      settings.time.hour,
      settings.time.minute,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }

    await Workmanager().registerPeriodicTask(
      reminderUniqueName,
      reminderTaskName,
      initialDelay: next.difference(now),
      frequency: const Duration(days: 1),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      inputData: {'hour': settings.time.hour, 'minute': settings.time.minute},
    );
    return true;
  }

  Future<void> disable() async {
    if (!isSupported) {
      return;
    }
    if (Platform.isIOS) {
      await notifications.cancelDailyReminder();
      return;
    }
    await _ensureInitialized();
    await Workmanager().cancelByUniqueName(reminderUniqueName);
  }

  Future<bool> showTestNotification() async {
    if (isSupported || Platform.isMacOS) {
      final granted = await notifications.requestPermission();
      if (!granted) {
        return false;
      }
    }
    await notifications.showReminder();
    return true;
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    await Workmanager().initialize(reminderCallbackDispatcher);
    _initialized = true;
  }
}
