import 'package:caliplan/domain/reminder_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderSettings', () {
    test('defaults are off at 18:00', () {
      const settings = ReminderSettings.defaults;

      expect(settings.enabled, isFalse);
      expect(settings.time.hour, 18);
      expect(settings.time.minute, 0);
    });

    test('copyWith changes only the requested fields', () {
      const settings = ReminderSettings.defaults;
      final updated = settings.copyWith(
        enabled: true,
        time: (hour: 7, minute: 30),
      );

      expect(updated.enabled, isTrue);
      expect(updated.time.hour, 7);
      expect(updated.time.minute, 30);
      expect(settings.enabled, isFalse);
    });
  });
}
