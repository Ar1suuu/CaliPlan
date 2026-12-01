import 'package:caliplan/domain/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Exercise', () {
    final exercise = Exercise(
      id: 1,
      name: 'Push-up',
      description: 'A basic push-up.',
      category: 'Arms',
      muscles: const ['Pectoralis major', 'Triceps brachii'],
      equipment: const ['Bodyweight'],
      cachedAt: DateTime(2026, 11, 29),
    );

    test('matches a muscle case-insensitively', () {
      expect(exercise.hasMuscle('pectoralis major'), isTrue);
      expect(exercise.hasMuscle('PECTORALIS MAJOR'), isTrue);
      expect(exercise.hasMuscle('Quadriceps'), isFalse);
    });

    test('keeps an optional image URL', () {
      const withImage = ExerciseSummary(
        id: 2,
        name: 'Pull-up',
        imageUrl: 'https://example.com/pull-up.jpg',
      );

      expect(withImage.imageUrl, isNotNull);
      expect(withImage.name, 'Pull-up');
    });
  });
}
