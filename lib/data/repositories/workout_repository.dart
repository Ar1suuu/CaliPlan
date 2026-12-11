import '../../domain/result.dart';
import '../../domain/workout.dart';
import '../local/daos/workout_dao.dart';

/// Workout reads and writes backed by drift.
class WorkoutRepository {
  WorkoutRepository({required this.dao});

  final WorkoutDao dao;

  Stream<List<WorkoutSummary>> watchAll() => dao.watchSummaries();

  Stream<WorkoutDetail?> watchDetail(int workoutId) =>
      dao.watchDetail(workoutId);

  Stream<WorkoutProgress> watchProgress() => dao.watchProgress();

  Future<Result<bool>> toggleDoneToday(int workoutId) async {
    try {
      return Success(await dao.toggleDoneToday(workoutId));
    } catch (error) {
      return Failure('Could not update today\'s completion.', cause: error);
    }
  }

  Future<Result<int>> save(WorkoutDraft draft) async {
    try {
      final id = await dao.save(draft);
      return Success(id);
    } catch (error) {
      return Failure('Could not save workout.', cause: error);
    }
  }

  Future<Result<void>> delete(int workoutId) async {
    try {
      await dao.deleteWorkout(workoutId);
      return const Success<void>(null);
    } catch (error) {
      return Failure('Could not delete workout.', cause: error);
    }
  }

  Future<Result<void>> addExercise({
    required int workoutId,
    required int exerciseId,
    int sets = 3,
    int reps = 10,
  }) async {
    try {
      await dao.addExercise(
        workoutId: workoutId,
        exerciseId: exerciseId,
        sets: sets,
        reps: reps,
      );
      return const Success<void>(null);
    } catch (error) {
      return Failure('Could not add exercise to workout.', cause: error);
    }
  }
}
