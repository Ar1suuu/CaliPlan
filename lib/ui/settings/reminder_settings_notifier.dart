import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../di/providers.dart';
import '../../domain/reminder_settings.dart';

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
      name: 'reminderSettings',
    );

/// Reads, persists and schedules the daily reminder.
class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() {
    final repo = ref.watch(settingsRepositoryProvider);
    return ReminderSettings(
      enabled: repo.reminderEnabled,
      time: (hour: repo.reminderHour, minute: repo.reminderMinute),
    );
  }

  /// Returns false when the platform denied notification permission.
  Future<bool> setEnabled(bool value) async {
    final repo = ref.read(settingsRepositoryProvider);
    if (!value) {
      state = state.copyWith(enabled: false);
      await repo.setReminderEnabled(false);
      await ref.read(reminderSchedulerProvider).disable();
      return true;
    }

    final granted = await ref.read(reminderSchedulerProvider).enable(state);
    state = state.copyWith(enabled: granted);
    await repo.setReminderEnabled(granted);
    return granted;
  }

  Future<void> setTime(TimeOfDay time) async {
    state = state.copyWith(time: (hour: time.hour, minute: time.minute));
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setReminderHour(time.hour);
    await repo.setReminderMinute(time.minute);
    if (state.enabled) {
      await ref.read(reminderSchedulerProvider).enable(state);
    }
  }
}
