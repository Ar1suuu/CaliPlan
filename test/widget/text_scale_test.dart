import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/domain/workout.dart';
import 'package:caliplan/ui/exercises/exercises_screen.dart';
import 'package:caliplan/ui/settings/settings_screen.dart';
import 'package:caliplan/ui/widgets/rest_timer_sheet.dart';
import 'package:caliplan/ui/workouts/workout_detail_screen.dart';
import 'package:caliplan/ui/workouts/workout_form_screen.dart';
import 'package:caliplan/ui/workouts/workouts_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

Exercise _exercise() {
  return Exercise(
    id: 1,
    name: 'Archer push-up progression',
    description: 'Start in a wide plank and shift your weight.',
    category: 'Chest',
    muscles: const ['Pectorals'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

void _scale(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('exercise feed survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(
      tester,
      seed: (database) => ExerciseDao(database).upsertAll([_exercise()]),
    );

    await tester.pumpWidget(wrapHarness(harness, const ExercisesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('MASTER YOUR\nBODYWEIGHT'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Exercise library'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Exercise library'), findsOneWidget);
  });

  testWidgets('settings survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(tester);

    await tester.pumpWidget(wrapHarness(harness, const SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Open source licences'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('workouts tab survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(
      tester,
      seed: (database) async {
        await ExerciseDao(database).upsertAll([_exercise()]);
        await WorkoutDao(database).save(
          const WorkoutDraft(
            name: 'Archer push day',
            weekday: 3,
            notes: 'Slow eccentrics and a long rest.',
            lines: [WorkoutLineDraft(exerciseId: 1)],
          ),
        );
      },
    );

    await tester.pumpWidget(wrapHarness(harness, const WorkoutsScreen()));
    await tester.pumpAndSettle();
  });

  testWidgets('workout form survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(
      tester,
      seed: (database) => ExerciseDao(database).upsertAll([_exercise()]),
    );

    await tester.pumpWidget(wrapHarness(harness, const WorkoutFormScreen()));
    await tester.pumpAndSettle();
  });

  testWidgets('workout detail survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(
      tester,
      seed: (database) async {
        await ExerciseDao(database).upsertAll([_exercise()]);
        await WorkoutDao(database).save(
          const WorkoutDraft(
            name: 'Archer push day',
            weekday: 3,
            notes: 'Slow eccentrics and a long rest.',
            lines: [WorkoutLineDraft(exerciseId: 1)],
          ),
        );
      },
    );

    await tester.pumpWidget(
      wrapHarness(harness, const WorkoutDetailScreen(workoutId: 1)),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Set tracker'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('rest timer survives 1.5x text scale', (tester) async {
    _scale(tester);

    final harness = await createHarness(tester);

    await tester.pumpWidget(
      wrapHarness(
        harness,
        const Scaffold(body: RestTimerSheet(initialSeconds: 90)),
      ),
    );
    await tester.pump();
  });
}
