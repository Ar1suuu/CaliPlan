import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/ui/exercises/exercises_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

Exercise _exercise(int id, String name) {
  return Exercise(
    id: id,
    name: name,
    description: 'Start in a plank. Lower your chest to the floor.',
    category: 'Chest',
    muscles: const ['Pectorals'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  testWidgets('shows the detail pane beside the library on wide screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = await createHarness(
      tester,
      seed: (database) =>
          ExerciseDao(database)
              .upsertAll([_exercise(1, 'Push-up'), _exercise(2, 'Pull-up')]),
    );

    await tester.pumpWidget(wrapHarness(harness, const ExercisesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Select an exercise'), findsOneWidget);
    await tester.ensureVisible(find.text('Push-up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push-up'));
    await tester.pumpAndSettle();

    expect(find.text('Select an exercise'), findsNothing);
    expect(find.text('How to perform'), findsOneWidget);
    expect(find.text('Starting prescription'), findsOneWidget);
  });
}
