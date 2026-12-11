import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/domain/workout.dart';
import 'package:caliplan/ui/exercises/exercise_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

Exercise _pushUp() {
  return Exercise(
    id: 1,
    name: 'Push-up',
    description: 'Start in a plank. Lower your chest to the floor.',
    category: 'Chest',
    muscles: const ['Pectorals', 'Triceps'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

Exercise _arnoldPress() {
  return Exercise(
    id: 2,
    name: 'Arnold Shoulder Press',
    description:
        'Press the bar overhead until your arms lock out. As shown here: '
        'https://www.youtube.com/watch?v=vj2w851ZHRM',
    category: 'Shoulders',
    muscles: const ['Deltoids', 'Triceps'],
    equipment: const ['Barbell'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  testWidgets('shows the exercise details and toggles favourite', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = await createHarness(
      tester,
      seed: (database) => ExerciseDao(database).upsertAll([_pushUp()]),
    );

    await tester.pumpWidget(
      wrapHarness(harness, const ExerciseDetailScreen(exerciseId: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Push-up'), findsOneWidget);
    expect(find.text('CHEST'), findsOneWidget);
    expect(find.text('How to perform'), findsOneWidget);
    expect(find.text('Start in a plank.'), findsOneWidget);
    expect(find.text('Starting prescription'), findsOneWidget);
    expect(find.text('Form cue'), findsOneWidget);
    expect(find.text('Pectorals'), findsOneWidget);
    expect(find.text('Demonstration'), findsNothing);

    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    final favourites = await tester.runAsync(
      () => ExerciseDao(harness.database).favouriteIds(),
    );
    expect(favourites, contains(1));

    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('shows a demonstration card for linked instructions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = await createHarness(
      tester,
      seed: (database) => ExerciseDao(database).upsertAll([_arnoldPress()]),
    );

    await tester.pumpWidget(
      wrapHarness(harness, const ExerciseDetailScreen(exerciseId: 2)),
    );
    await tester.pumpAndSettle();

    expect(find.text('How to perform'), findsOneWidget);
    expect(find.text('Demonstration'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsOneWidget);
    expect(
      find.text('https://www.youtube.com/watch?v=vj2w851ZHRM'),
      findsOneWidget,
    );
    expect(find.textContaining('As shown here'), findsNothing);
  });

  testWidgets('adds the exercise to an existing routine', (tester) async {
    final harness = await createHarness(
      tester,
      seed: (database) async {
        await ExerciseDao(database).upsertAll([_pushUp()]);
        await WorkoutDao(database).save(
          const WorkoutDraft(
            name: 'Push day',
            lines: [WorkoutLineDraft(exerciseId: 1)],
          ),
        );
      },
    );

    await tester.pumpWidget(
      wrapHarness(harness, const ExerciseDetailScreen(exerciseId: 1)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add to workout'));
    await tester.pumpAndSettle();

    expect(find.text('Push day'), findsOneWidget);
    await tester.tap(find.text('Push day'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Added to Push day'), findsOneWidget);
    final detail = await tester.runAsync(
      () => WorkoutDao(harness.database).watchDetail(1).first,
    );
    expect(detail, isNotNull);
    expect(detail!.lines, hasLength(2));

    await tester.pump(const Duration(seconds: 5));
  });
}
