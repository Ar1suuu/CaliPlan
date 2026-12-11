import 'package:shared_preferences/shared_preferences.dart';

/// Small typed wrapper around the preferences that must survive a restart.
class SettingsRepository {
  SettingsRepository(this.prefs);

  static const String _themeModeKey = 'theme_mode';
  static const String _reminderEnabledKey = 'reminder_enabled';
  static const String _reminderHourKey = 'reminder_hour';
  static const String _reminderMinuteKey = 'reminder_minute';
  static const String _lastSyncKey = 'last_sync';

  final SharedPreferences prefs;

  String? get themeMode => prefs.getString(_themeModeKey);

  Future<void> setThemeMode(String mode) =>
      prefs.setString(_themeModeKey, mode);

  bool get reminderEnabled => prefs.getBool(_reminderEnabledKey) ?? false;

  Future<void> setReminderEnabled(bool value) =>
      prefs.setBool(_reminderEnabledKey, value);

  int get reminderHour => prefs.getInt(_reminderHourKey) ?? 18;

  Future<void> setReminderHour(int value) =>
      prefs.setInt(_reminderHourKey, value);

  int get reminderMinute => prefs.getInt(_reminderMinuteKey) ?? 0;

  Future<void> setReminderMinute(int value) =>
      prefs.setInt(_reminderMinuteKey, value);

  DateTime? get lastSync {
    final raw = prefs.getString(_lastSyncKey);
    if (raw == null) {
      return null;
    }
    return DateTime.tryParse(raw);
  }

  Future<void> setLastSync(DateTime value) =>
      prefs.setString(_lastSyncKey, value.toIso8601String());
}
