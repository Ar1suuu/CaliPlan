import 'package:caliplan/app.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/widget_harness.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  final harness = await createHarness(
    tester,
    seed: (database) => ExerciseDao(database).upsertAll([
      Exercise(
        id: 1,
        name: 'Push-up',
        description: 'Start in a plank and lower your chest to the floor.',
        category: 'Chest',
        muscles: const ['Pectorals', 'Triceps'],
        equipment: const ['Bodyweight'],
        cachedAt: DateTime(2026, 12, 1),
      ),
    ]),
  );

  await tester.pumpWidget(wrapHarnessScope(harness, const CaliPlanApp()));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('starts on the exercises tab', (tester) async {
    await _pumpApp(tester);

    expect(find.text('MASTER YOUR\nBODYWEIGHT'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation switches tabs', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Workouts'));
    await _settle(tester);

    expect(find.text('Weekly momentum'), findsOneWidget);
    expect(find.text('No routines yet'), findsOneWidget);
  });

  testWidgets('settings switches the app to dark mode', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await _settle(tester);

    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await _settle(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
