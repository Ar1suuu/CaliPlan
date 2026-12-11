import 'package:caliplan/ui/settings/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

void main() {
  testWidgets('persists the theme mode and reminder preference', (
    tester,
  ) async {
    final harness = await createHarness(tester);

    await tester.pumpWidget(wrapHarness(harness, const SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(harness.prefs.getString('theme_mode'), 'dark');

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();
    expect(harness.prefs.getBool('reminder_enabled'), isTrue);
    expect(find.text('Reminder time'), findsOneWidget);
    expect(find.text('Send test notification'), findsOneWidget);

    // Rebuild with a fresh provider container but the same preferences.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(wrapHarness(harness, const SettingsScreen()));
    await tester.pumpAndSettle();

    final segmented = tester.widget<SegmentedButton<ThemeMode>>(
      find.byType(SegmentedButton<ThemeMode>),
    );
    expect(segmented.selected, {ThemeMode.dark});

    final reminder = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(reminder.value, isTrue);
  });
}
