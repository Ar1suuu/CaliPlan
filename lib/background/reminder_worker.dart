import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import 'notification_service.dart';

const String reminderTaskName = 'caliplan_daily_reminder';
const String reminderUniqueName = 'caliplan.dailyReminder';

/// Runs in Workmanager's background isolate.
@pragma('vm:entry-point')
void reminderCallbackDispatcher() {
  DartPluginRegistrant.ensureInitialized();

  Workmanager().executeTask((task, inputData) async {
    final service = NotificationService(FlutterLocalNotificationsPlugin());
    await service.initialize();
    await service.showReminder();
    return true;
  });
}
