import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/data/repositories/workout_repository.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/domain/result.dart';
import 'package:caliplan/domain/workout.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise(int id, String name) {
  return Exercise(
    id: id,
    name: name,
    description: '',
    category: 'Arms',
    muscles: const [],
    equipment: const [],
    cachedAt: DateTime(2026, 11, 30),
  );
}

void main() {
  late AppDatabase database;
  late WorkoutRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = WorkoutRepository(dao: WorkoutDao(database));
    await ExerciseDao(database)
        .upsertAll([_exercise(1, 'Push-up'), _exercise(2, 'Pull-up')]);
  });

  tearDown(() => database.close());

  group('WorkoutRepository', () {
    test('saves a draft and exposes its weekday and count', () async {
      final result = await repository.save(
        const WorkoutDraft(
          name: 'Push day',
          weekday: 3,
          notes: 'Chest and triceps',
          lines: [WorkoutLineDraft(exerciseId: 1, sets: 4, reps: 8)],
        ),
      );

      expect(result, isA<Success<int>>());

      final summaries = await repository.watchAll().first;
      expect(summaries, hasLength(1));
      expect(summaries.single.name, 'Push day');
      expect(summaries.single.weekday, 3);
      expect(summaries.single.exerciseCount, 1);
      expect(summaries.single.notes, 'Chest and triceps');

      final detail = await repository.watchDetail(summaries.single.id).first;
      expect(detail!.lines.single.exerciseName, 'Push-up');
    });

    test('updates, adds an exercise and deletes', () async {
      final saved = await repository.save(
        const WorkoutDraft(
          name: 'Old name',
          weekday: 1,
          lines: [WorkoutLineDraft(exerciseId: 1)],
        ),
      );
      final id = saved.valueOrNull!;

      final updated = await repository.save(
        WorkoutDraft(
          id: id,
          name: 'New name',
          weekday: 6,
          lines: const [WorkoutLineDraft(exerciseId: 2)],
        ),
      );
      expect(updated, isA<Success<int>>());

      final added = await repository.addExercise(
        workoutId: id,
        exerciseId: 1,
        sets: 5,
        reps: 5,
      );
      expect(added, isA<Success<void>>());

      final detail = await repository.watchDetail(id).first;
      expect(detail!.summary.name, 'New name');
      expect(detail.summary.weekday, 6);
      expect(detail.lines.map((line) => line.exerciseName), [
        'Pull-up',
        'Push-up',
      ]);

      final deleted = await repository.delete(id);
      expect(deleted, isA<Success<void>>());
      expect(await repository.watchAll().first, isEmpty);
    });

    test(
      'returns a failure when a line points at an unknown exercise',
      () async {
        final result = await repository.save(
          const WorkoutDraft(
            name: 'Broken',
            lines: [WorkoutLineDraft(exerciseId: 99)],
          ),
        );

        expect(result, isA<Failure<int>>());
        expect(result.messageOrNull, contains('save workout'));
        expect(await repository.watchAll().first, isEmpty);
      },
    );
  });
}
