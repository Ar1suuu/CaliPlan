import 'package:drift/drift.dart';

import '../../../domain/workout.dart';
import '../app_database.dart';

part 'workout_dao.g.dart';

@DriftAccessor(tables: [Workouts, WorkoutLines, Exercises, WorkoutLogs])
class WorkoutDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDaoMixin {
  WorkoutDao(super.db);

  Stream<WorkoutProgress> watchProgress() {
    return select(workoutLogs).watch().map((rows) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      final weekStart = todayStart.subtract(
        Duration(days: now.weekday - DateTime.monday),
      );
      final doneToday = <int>{};
      var weeklySessions = 0;

      for (final row in rows) {
        final completedAt = row.completedAt;
        if (!completedAt.isBefore(todayStart) &&
            completedAt.isBefore(todayEnd)) {
          doneToday.add(row.workoutId);
        }
        if (!completedAt.isBefore(weekStart)) {
          weeklySessions++;
        }
      }

      return WorkoutProgress(
        doneToday: doneToday,
        weeklySessions: weeklySessions,
      );
    });
  }

  Future<bool> toggleDoneToday(int workoutId, {DateTime? at}) async {
    final now = at ?? DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    final existing =
        await (select(workoutLogs)..where(
              (row) =>
                  row.workoutId.equals(workoutId) &
                  row.completedAt.isBiggerOrEqualValue(todayStart) &
                  row.completedAt.isSmallerThanValue(todayEnd),
            ))
            .getSingleOrNull();

    if (existing != null) {
      await (delete(
        workoutLogs,
      )..where((row) => row.id.equals(existing.id))).go();
      return false;
    }

    await into(workoutLogs).insert(
      WorkoutLogsCompanion.insert(workoutId: workoutId, completedAt: now),
    );
    return true;
  }

  Stream<List<WorkoutSummary>> watchSummaries() {
    final lineCount = workoutLines.id.count();
    final query =
        select(workouts).join([
            leftOuterJoin(
              workoutLines,
              workoutLines.workoutId.equalsExp(workouts.id),
            ),
          ])
          ..addColumns([lineCount])
          ..groupBy([workouts.id])
          ..orderBy([OrderingTerm.desc(workouts.createdAt)]);

    return query.watch().map(
      (rows) => rows
          .map((row) {
            final workout = row.readTable(workouts);
            return WorkoutSummary(
              id: workout.id,
              name: workout.name,
              weekday: workout.weekday,
              notes: workout.notes,
              exerciseCount: row.read(lineCount) ?? 0,
              createdAt: workout.createdAt,
            );
          })
          .toList(growable: false),
    );
  }

  Stream<WorkoutDetail?> watchDetail(int workoutId) {
    final query =
        select(workouts).join([
            leftOuterJoin(
              workoutLines,
              workoutLines.workoutId.equalsExp(workouts.id),
            ),
            leftOuterJoin(
              exercises,
              exercises.id.equalsExp(workoutLines.exerciseId),
            ),
          ])
          ..where(workouts.id.equals(workoutId))
          ..orderBy([OrderingTerm.asc(workoutLines.position)]);

    // Watching the join keeps the detail in sync when a line is added,
    // reordered or removed without touching the workouts row.
    return query.watch().map((rows) {
      if (rows.isEmpty) {
        return null;
      }

      final workout = rows.first.readTable(workouts);
      final lines = <WorkoutLine>[];
      for (final row in rows) {
        final line = row.readTableOrNull(workoutLines);
        final exercise = row.readTableOrNull(exercises);
        if (line == null || exercise == null) {
          continue;
        }
        lines.add(
          WorkoutLine(
            id: line.id,
            exerciseId: line.exerciseId,
            exerciseName: exercise.name,
            sets: line.sets,
            reps: line.reps,
            position: line.position,
            imageUrl: exercise.imageUrl,
          ),
        );
      }

      return WorkoutDetail(
        summary: WorkoutSummary(
          id: workout.id,
          name: workout.name,
          weekday: workout.weekday,
          notes: workout.notes,
          exerciseCount: lines.length,
          createdAt: workout.createdAt,
        ),
        lines: lines,
      );
    });
  }

  Future<int> save(WorkoutDraft draft) {
    return transaction(() async {
      final int workoutId;
      if (draft.id == null) {
        workoutId = await into(workouts).insert(
          WorkoutsCompanion.insert(
            name: draft.name,
            weekday: Value(draft.weekday),
            notes: Value(draft.notes),
          ),
        );
      } else {
        workoutId = draft.id!;
        await (update(
          workouts,
        )..where((row) => row.id.equals(workoutId))).write(
          WorkoutsCompanion(
            name: Value(draft.name),
            weekday: Value(draft.weekday),
            notes: Value(draft.notes),
          ),
        );
        await (delete(
          workoutLines,
        )..where((row) => row.workoutId.equals(workoutId))).go();
      }

      for (var index = 0; index < draft.lines.length; index++) {
        final line = draft.lines[index];
        await into(workoutLines).insert(
          WorkoutLinesCompanion.insert(
            workoutId: workoutId,
            exerciseId: line.exerciseId,
            sets: Value(line.sets),
            reps: Value(line.reps),
            position: Value(index),
          ),
        );
      }
      return workoutId;
    });
  }

  Future<void> addExercise({
    required int workoutId,
    required int exerciseId,
    int sets = 3,
    int reps = 10,
  }) async {
    final existing = await (select(
      workoutLines,
    )..where((row) => row.workoutId.equals(workoutId))).get();
    await into(workoutLines).insert(
      WorkoutLinesCompanion.insert(
        workoutId: workoutId,
        exerciseId: exerciseId,
        sets: Value(sets),
        reps: Value(reps),
        position: Value(existing.length),
      ),
    );
  }

  Future<void> deleteWorkout(int workoutId) async {
    await (delete(workouts)..where((row) => row.id.equals(workoutId))).go();
  }
}
