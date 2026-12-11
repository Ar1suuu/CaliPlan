/// A workout row shown in the workouts tab.
class WorkoutSummary {
  const WorkoutSummary({
    required this.id,
    required this.name,
    required this.exerciseCount,
    required this.createdAt,
    this.weekday,
    this.notes = '',
  });

  final int id;
  final String name;

  /// 1 = Monday, 7 = Sunday. Null means no planned day.
  final int? weekday;
  final String notes;
  final int exerciseCount;
  final DateTime createdAt;
}

/// Completion state for the workouts tab and detail screen.
class WorkoutProgress {
  const WorkoutProgress({this.doneToday = const {}, this.weeklySessions = 0});

  /// Workout ids that have a completion log today.
  final Set<int> doneToday;

  /// Number of completion logs since Monday.
  final int weeklySessions;

  bool isDoneToday(int workoutId) => doneToday.contains(workoutId);
}

/// A saved workout with its exercises.
class WorkoutDetail {
  const WorkoutDetail({required this.summary, required this.lines});

  final WorkoutSummary summary;
  final List<WorkoutLine> lines;
}

/// One exercise inside a saved workout.
class WorkoutLine {
  const WorkoutLine({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.position,
    this.imageUrl,
  });

  final int id;
  final int exerciseId;
  final String exerciseName;
  final int sets;
  final int reps;
  final int position;
  final String? imageUrl;
}

/// Editable workout data used by the form.
class WorkoutDraft {
  const WorkoutDraft({
    this.id,
    this.name = '',
    this.weekday,
    this.notes = '',
    this.lines = const [],
  });

  final int? id;
  final String name;
  final int? weekday;
  final String notes;
  final List<WorkoutLineDraft> lines;

  bool get isNew => id == null;
}

/// One editable exercise row inside [WorkoutDraft].
class WorkoutLineDraft {
  const WorkoutLineDraft({
    required this.exerciseId,
    this.sets = 3,
    this.reps = 10,
    this.position = 0,
  });

  final int exerciseId;
  final int sets;
  final int reps;
  final int position;
}
