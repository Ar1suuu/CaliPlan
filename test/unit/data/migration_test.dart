import 'dart:io';

import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/local/daos/workout_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/domain/workout.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('migrates a v1 database to v2 and keeps existing workouts', () async {
    final directory = await Directory.systemTemp.createTemp('caliplan_migrate');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/caliplan.sqlite');

    final v1 = AppDatabase(NativeDatabase(file));
    await ExerciseDao(v1).upsertAll([
      Exercise(
        id: 1,
        name: 'Push-up',
        description: '',
        category: 'Chest',
        muscles: const ['Pectorals'],
        equipment: const ['Bodyweight'],
        cachedAt: DateTime(2026, 12, 1),
      ),
    ]);
    final workoutId = await WorkoutDao(v1).save(
      const WorkoutDraft(
        name: 'Push day',
        lines: [WorkoutLineDraft(exerciseId: 1)],
      ),
    );

    // Simulate the shipped v1 schema: no completion logs, version 1.
    await v1.customStatement('DROP TABLE workout_logs');
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    final v2 = AppDatabase(NativeDatabase(file));
    addTearDown(v2.close);

    final workouts = await v2.select(v2.workouts).get();
    expect(workouts, hasLength(1));
    expect(workouts.single.name, 'Push day');
    expect(await v2.select(v2.workoutLines).get(), hasLength(1));
    expect(await v2.select(v2.workoutLogs).get(), isEmpty);

    await WorkoutDao(v2).toggleDoneToday(workoutId, at: DateTime.now());
    expect(await v2.select(v2.workoutLogs).get(), hasLength(1));
  });
}
