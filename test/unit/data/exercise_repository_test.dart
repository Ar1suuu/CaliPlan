import 'dart:convert';
import 'dart:io';

import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/data/remote/dto/exercise_info_dto.dart';
import 'package:caliplan/data/remote/wger_api.dart';
import 'package:caliplan/data/repositories/exercise_repository.dart';
import 'package:caliplan/domain/result.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWgerApi extends Mock implements WgerApi {}

void main() {
  late AppDatabase database;
  late ExerciseDao dao;
  late _MockWgerApi api;
  late ExerciseRepository repository;
  late ExerciseInfoPageDto page;

  setUpAll(() {
    final json = jsonDecode(
      File('test/fixtures/wger_exerciseinfo_page.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    page = ExerciseInfoPageDto.fromJson({...json, 'next': null});
  });

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = ExerciseDao(database);
    api = _MockWgerApi();
    repository = ExerciseRepository(api: api, dao: dao);
  });

  tearDown(() => database.close());

  group('ExerciseRepository.refresh', () {
    test('fetches a page and upserts it', () async {
      when(() => api.getExercises(limit: 100, offset: 0))
          .thenAnswer((_) async => page);

      final result = await repository.refresh();

      expect(result, isA<Success<int>>());
      expect(result.valueOrNull, page.results.length);
      expect(await dao.watchAll().first, hasLength(page.results.length));
    });

    test('returns a failure but keeps the cache when offline', () async {
      when(() => api.getExercises(limit: 100, offset: 0))
          .thenAnswer((_) async => page);
      await repository.refresh();

      when(() => api.getExercises(limit: 100, offset: 0)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: 'exerciseinfo/'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.refresh();

      expect(result, isA<Failure<int>>());
      expect(result.messageOrNull, contains('cached'));
      expect(await dao.watchAll().first, hasLength(page.results.length));
    });
  });

  group('ExerciseRepository.toggleFavourite', () {
    test('flips the favourite flag', () async {
      when(() => api.getExercises(limit: 100, offset: 0))
          .thenAnswer((_) async => page);
      await repository.refresh();

      final exercise = (await dao.watchAll().first).first;
      final result = await repository.toggleFavourite(exercise);

      expect(result, isA<Success<void>>());
      final updated = (await dao.watchAll().first).firstWhere(
        (item) => item.id == exercise.id,
      );
      expect(updated.isFavourite, isTrue);
    });
  });
}
