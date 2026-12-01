import 'package:caliplan/domain/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Workout models', () {
    test('a draft without an id is new', () {
      const draft = WorkoutDraft();

      expect(draft.isNew, isTrue);
      expect(draft.name, isEmpty);
      expect(draft.lines, isEmpty);
    });

    test('a draft with an id is an edit', () {
      const draft = WorkoutDraft(id: 7, name: 'Push day');

      expect(draft.isNew, isFalse);
      expect(draft.name, 'Push day');
    });

    test('draft lines use the default 3 sets of 10 reps', () {
      const line = WorkoutLineDraft(exerciseId: 4);

      expect(line.sets, 3);
      expect(line.reps, 10);
      expect(line.position, 0);
    });

    test('a summary keeps the planned weekday and count', () {
      final summary = WorkoutSummary(
        id: 3,
        name: 'Pull day',
        exerciseCount: 5,
        weekday: 2,
        createdAt: DateTime(2026, 11, 29),
      );

      expect(summary.weekday, 2);
      expect(summary.exerciseCount, 5);
      expect(summary.notes, isEmpty);
    });
  });
}
