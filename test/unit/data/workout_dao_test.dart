import 'dart:async';

import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/domain/exercise.dart';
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
  late WorkoutDao dao;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    dao = WorkoutDao(database);
    await ExerciseDao(database).upsertAll([
      _exercise(1, 'Push-up'),
      _exercise(2, 'Pull-up'),
      _exercise(3, 'Dip'),
    ]);
  });

  tearDown(() => database.close());

  group('WorkoutDao', () {
    test('saves a draft and returns it as a summary', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Push day',
          weekday: 1,
          notes: 'Chest and triceps',
          lines: [
            WorkoutLineDraft(exerciseId: 1, sets: 4, reps: 8),
            WorkoutLineDraft(exerciseId: 3, sets: 3, reps: 12),
          ],
        ),
      );

      final summaries = await dao.watchSummaries().first;

      expect(summaries, hasLength(1));
      expect(summaries.single.id, id);
      expect(summaries.single.name, 'Push day');
      expect(summaries.single.weekday, 1);
      expect(summaries.single.exerciseCount, 2);
      expect(summaries.single.notes, 'Chest and triceps');
    });

    test('reads the detail in position order', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Pull day',
          lines: [
            WorkoutLineDraft(exerciseId: 2, sets: 4, reps: 6),
            WorkoutLineDraft(exerciseId: 3, sets: 3, reps: 10),
          ],
        ),
      );

      final detail = await dao.watchDetail(id).first;

      expect(detail, isNotNull);
      expect(detail!.lines.map((line) => line.exerciseName), [
        'Pull-up',
        'Dip',
      ]);
      expect(detail.lines.map((line) => line.position), [0, 1]);
      expect(detail.summary.exerciseCount, 2);
    });

    test('updates an existing workout and replaces its lines', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Old name',
          lines: [WorkoutLineDraft(exerciseId: 1)],
        ),
      );

      await dao.save(
        WorkoutDraft(
          id: id,
          name: 'New name',
          weekday: 5,
          lines: const [WorkoutLineDraft(exerciseId: 2, sets: 5, reps: 5)],
        ),
      );

      final detail = await dao.watchDetail(id).first;

      expect(detail!.summary.name, 'New name');
      expect(detail.summary.weekday, 5);
      expect(detail.lines, hasLength(1));
      expect(detail.lines.single.exerciseName, 'Pull-up');
      expect(detail.lines.single.sets, 5);
    });

    test('adds an exercise at the end of a workout', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Push day',
          lines: [WorkoutLineDraft(exerciseId: 1)],
        ),
      );

      final first = Completer<WorkoutDetail>();
      final updated = Completer<WorkoutDetail>();
      final subscription = dao.watchDetail(id).listen((detail) {
        if (detail == null) {
          return;
        }
        if (!first.isCompleted) {
          first.complete(detail);
        } else if (detail.lines.length == 2 && !updated.isCompleted) {
          updated.complete(detail);
        }
      });
      addTearDown(subscription.cancel);
      final initial = await first.future;
      expect(initial.lines, hasLength(1));

      await dao.addExercise(workoutId: id, exerciseId: 3, sets: 4, reps: 6);
      final detail = await updated.future.timeout(const Duration(seconds: 2));

      expect(detail.lines.map((line) => line.exerciseName), [
        'Push-up',
        'Dip',
      ]);
      expect(detail.summary.exerciseCount, 2);
      expect(detail.lines.last.position, 1);
      expect(detail.lines.last.sets, 4);
      expect(detail.lines.last.reps, 6);
    });

    test('deletes a workout and its lines', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Delete me',
          lines: [WorkoutLineDraft(exerciseId: 1)],
        ),
      );

      await dao.deleteWorkout(id);

      expect(await dao.watchSummaries().first, isEmpty);
      expect(await database.select(database.workoutLines).get(), isEmpty);
    });

    test('toggles done today and counts the current week', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Push day',
          lines: [WorkoutLineDraft(exerciseId: 1)],
        ),
      );
      final now = DateTime.now();

      expect(await dao.toggleDoneToday(id, at: now), isTrue);

      var progress = await dao.watchProgress().first;
      expect(progress.doneToday, {id});
      expect(progress.weeklySessions, 1);
      expect(progress.isDoneToday(id), isTrue);

      expect(await dao.toggleDoneToday(id, at: now), isFalse);

      progress = await dao.watchProgress().first;
      expect(progress.doneToday, isEmpty);
      expect(progress.weeklySessions, 0);
    });

    test('deleting a workout removes its completion logs', () async {
      final id = await dao.save(
        const WorkoutDraft(
          name: 'Pull day',
          lines: [WorkoutLineDraft(exerciseId: 2)],
        ),
      );
      await dao.toggleDoneToday(id, at: DateTime.now());

      await dao.deleteWorkout(id);

      expect(await database.select(database.workoutLogs).get(), isEmpty);
    });
  });
}
