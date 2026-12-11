import 'package:caliplan/domain/exercise.dart';
import 'package:caliplan/ui/exercises/exercise_feed_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise(
  int id,
  String name, {
  String category = 'Chest',
  List<String> muscles = const ['Pectorals'],
  String? imageUrl,
}) {
  return Exercise(
    id: id,
    name: name,
    description: '',
    category: category,
    muscles: muscles,
    equipment: const ['Bodyweight'],
    imageUrl: imageUrl,
    cachedAt: DateTime(2026, 12, 1),
  );
}

void main() {
  final pushUp = _exercise(1, 'Push-up');
  final pullUp = _exercise(
    2,
    'Pull-up',
    category: 'Back',
    muscles: const ['Lats', 'Biceps'],
  );
  final lever = _exercise(
    3,
    'Front lever',
    category: 'Core',
    muscles: const ['Abs'],
    imageUrl: 'https://example.com/lever.jpg',
  );
  final exercises = [pushUp, pullUp, lever];

  ExerciseFeedState state({
    String query = '',
    String? debouncedQuery,
    String? muscle,
  }) {
    return ExerciseFeedState(
      exercises: exercises,
      query: query,
      debouncedQuery: debouncedQuery ?? query,
      muscle: muscle,
      isLoading: false,
    );
  }

  group('ExerciseFeedState.visible', () {
    test('matches name, category and muscle case-insensitively', () {
      expect(state(query: 'PUSH').visible, [pushUp]);
      expect(state(query: 'back').visible, [pullUp]);
      expect(state(query: 'biceps').visible, [pullUp]);
    });

    test('combines the muscle chip with the text query', () {
      expect(state(query: 'pull', muscle: 'Lats').visible, [pullUp]);
      expect(state(query: 'push', muscle: 'Lats').visible, isEmpty);
    });

    test('uses the debounced query for filtering', () {
      expect(state(query: 'lev', debouncedQuery: 'push').visible, [pushUp]);
    });
  });

  test('muscleOptions are unique and sorted', () {
    expect(state().muscleOptions, ['Abs', 'Biceps', 'Lats', 'Pectorals']);
  });

  test('featured prefers an exercise with an image and leaves the grid', () {
    final feed = state();
    expect(feed.featured, lever);
    expect(feed.gridItems.map((item) => item.id), [1, 2]);
  });

  test('hasFilters reflects the query and the muscle chip', () {
    expect(state().hasFilters, isFalse);
    expect(state(query: 'push').hasFilters, isTrue);
    expect(state(muscle: 'Lats').hasFilters, isTrue);
    expect(state(debouncedQuery: '').hasFilters, isFalse);
  });
}
