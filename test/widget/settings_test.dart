import 'package:caliplan/ui/settings/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

void main() {
  testWidgets('persists the theme mode across rebuilds', (
    tester,
  ) async {
    final harness = await createHarness(tester);

    await tester.pumpWidget(wrapHarness(harness, const SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(harness.prefs.getString('theme_mode'), 'dark');

    // Rebuild with a fresh provider container but the same preferences.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(wrapHarness(harness, const SettingsScreen()));
    await tester.pumpAndSettle();

    final segmented = tester.widget<SegmentedButton<ThemeMode>>(
      find.byType(SegmentedButton<ThemeMode>),
    );
    expect(segmented.selected, {ThemeMode.dark});

    expect(find.text('About'), findsOneWidget);
    expect(find.text('Exercise data'), findsOneWidget);
  });
}
