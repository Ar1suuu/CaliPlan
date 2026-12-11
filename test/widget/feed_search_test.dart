import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/ui/exercises/exercises_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/widget_harness.dart';

Exercise _exercise(int id, String name, String category) {
  return Exercise(
    id: id,
    name: name,
    description: '',
    category: category,
    muscles: const ['Pectorals'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  testWidgets('filters by the search debounce and favourites', (tester) async {
    final harness = await createHarness(
      tester,
      seed: (database) async {
        final dao = ExerciseDao(database);
        await dao.upsertAll([
          _exercise(1, 'Dip', 'Triceps'),
          _exercise(2, 'Pull-up', 'Back'),
        ]);
        await dao.setFavourite(2, value: true);
      },
    );

    await tester.pumpWidget(wrapHarness(harness, const ExercisesScreen()));
    await tester.pumpAndSettle();

    // Dip sorts first and is already in the grid.
    await tester.enterText(find.byType(TextField), 'pull');
    await tester.pump(const Duration(milliseconds: 100));

    // The debounce has not fired, so the previous list is still visible.
    expect(find.text('Dip'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Dip'), findsNothing);
    expect(find.text('Pull-up'), findsOneWidget);

    // Clear the search, then the Favourites chip shows the saved collection.
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();

    expect(find.text('Pull-up'), findsOneWidget);
    expect(find.text('Dip'), findsNothing);
  });
}
