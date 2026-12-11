/// Reminder configuration.
///
/// The time is a Dart 3 record: `(hour: 18, minute: 0)`.
class ReminderSettings {
  const ReminderSettings({required this.enabled, required this.time});

  static const ReminderSettings defaults = ReminderSettings(
    enabled: false,
    time: (hour: 18, minute: 0),
  );

  final bool enabled;
  final ({int hour, int minute}) time;

  ReminderSettings copyWith({bool? enabled, ({int hour, int minute})? time}) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      time: time ?? this.time,
    );
  }
}
