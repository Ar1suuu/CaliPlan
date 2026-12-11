import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/ui/workouts/workout_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

Exercise _exercise(int id, String name) {
  return Exercise(
    id: id,
    name: name,
    description: '',
    category: 'Chest',
    muscles: const ['Pectorals'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

Widget _formApp(WidgetHarness harness) {
  final router = GoRouter(
    initialLocation: '/workouts/new',
    routes: [
      GoRoute(
        path: '/workouts',
        builder: (context, state) =>
            const Scaffold(body: Text('workouts list')),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const WorkoutFormScreen(),
          ),
        ],
      ),
    ],
  );
  return wrapHarnessRouter(harness, router);
}

void main() {
  testWidgets('creates a routine with an exercise', (tester) async {
    final harness = await createHarness(
      tester,
      seed: (database) =>
          ExerciseDao(database)
              .upsertAll([_exercise(1, 'Push-up'), _exercise(2, 'Pull-up')]),
    );

    await tester.pumpWidget(_formApp(harness));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Push day');
    await tester.ensureVisible(find.text('Add exercise'));
    await tester.pumpAndSettle();
    // The form's bottom action bar overlays the last 68 px of the list, so the
    // button can be "visible" but still underneath it.
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();

    expect(find.text('Push-up'), findsOneWidget);
    await tester.tap(find.text('Push-up'));
    await tester.pumpAndSettle();

    expect(find.text('SETS'), findsOneWidget);
    expect(find.text('REPS'), findsOneWidget);

    await tester.tap(find.text('Create routine'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final summaries = await tester.runAsync(
      () => WorkoutDao(harness.database).watchSummaries().first,
    );
    expect(summaries, isNotNull);
    expect(summaries!, hasLength(1));
    expect(summaries.single.name, 'Push day');
    expect(summaries.single.exerciseCount, 1);

    // Expire the snackbar and route transition before teardown.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('requires a name and at least one exercise', (tester) async {
    final harness = await createHarness(tester);

    await tester.pumpWidget(_formApp(harness));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create routine'));
    await tester.pump();

    expect(find.text('Give the routine a name.'), findsOneWidget);
    expect(
      find.text('Add at least one exercise before saving.'),
      findsOneWidget,
    );

    final summaries = await tester.runAsync(
      () => WorkoutDao(harness.database).watchSummaries().first,
    );
    expect(summaries, isEmpty);
  });
}
