import 'dart:convert';
import 'dart:io';

import 'package:caliplan/data/mappers/exercise_mapper.dart';
import 'package:caliplan/data/remote/dto/exercise_info_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ExerciseInfoPageDto page;

  setUpAll(() {
    final json = jsonDecode(
      File('test/fixtures/wger_exerciseinfo_page.json').readAsStringSync(),
    );
    page = ExerciseInfoPageDto.fromJson(json as Map<String, dynamic>);
  });

  group('mapExercise', () {
    test('uses the English translation, not the first language', () {
      final exercise = mapExercise(
        page.results.first,
        cachedAt: DateTime(2026, 11, 30),
      );

      expect(exercise.name, '2 Handed Kettlebell Swing');
      expect(exercise.category, 'Abs');
      expect(exercise.equipment, ['Kettlebell']);
      expect(exercise.muscles, ['Hamstrings', 'Glutes', 'Quads', 'Abs']);
      expect(exercise.hasMuscle('quads'), isTrue);
    });

    test('strips HTML from the description', () {
      final exercise = mapExercise(
        page.results.first,
        cachedAt: DateTime(2026, 11, 30),
      );

      expect(exercise.description, isNotEmpty);
      expect(exercise.description.contains('<'), isFalse);
      expect(exercise.description.contains('&nbsp;'), isFalse);
    });

    test('prefers the main image thumbnail', () {
      final seated = page.results.firstWhere((dto) => dto.id == 12);
      final exercise = mapExercise(seated, cachedAt: DateTime(2026, 11, 30));

      expect(exercise.imageUrl, contains('400x400'));
      expect(exercise.name, 'Seated Hip Adduction');
    });

    test('keeps a missing image as null', () {
      final kettlebell = page.results.firstWhere((dto) => dto.id == 9);
      final exercise = mapExercise(
        kettlebell,
        cachedAt: DateTime(2026, 11, 30),
      );

      expect(exercise.imageUrl, isNull);
    });

    test('marks favourites from the cached state', () {
      final exercise = mapExercise(
        page.results.first,
        cachedAt: DateTime(2026, 11, 30),
        isFavourite: true,
      );

      expect(exercise.isFavourite, isTrue);
    });
  });
}
