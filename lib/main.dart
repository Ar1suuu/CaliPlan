import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'background/notification_service.dart';
import 'background/reminder_scheduler.dart';
import 'data/repositories/settings_repository.dart';
import 'di/providers.dart';
import 'domain/reminder_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs);

  // Re-register the daily reminder after a restart. Android re-registers the
  // Workmanager worker; iOS re-schedules the calendar notification. Desktop
  // only keeps the preference. A reminder failure must never block startup.
  if (settings.reminderEnabled) {
    try {
      final scheduler = ReminderScheduler(
        notifications: NotificationService(FlutterLocalNotificationsPlugin()),
      );
      await scheduler.enable(
        ReminderSettings(
          enabled: true,
          time: (hour: settings.reminderHour, minute: settings.reminderMinute),
        ),
      );
    } catch (error, stack) {
      debugPrint('Could not re-register the daily reminder: $error');
      debugPrintStack(stackTrace: stack);
    }
  }

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const CaliPlanApp(),
    ),
  );
}
