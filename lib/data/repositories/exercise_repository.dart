import 'package:dio/dio.dart';

import '../../domain/exercise.dart';
import '../../domain/result.dart';
import '../local/daos/exercise_dao.dart';
import '../mappers/exercise_mapper.dart';
import '../remote/wger_api.dart';

/// Offline-first access to the exercise cache.
///
/// The UI reads the drift stream; [refresh] pulls wger pages and upserts them.
class ExerciseRepository {
  ExerciseRepository({required this.api, required this.dao});

  static const int _pageSize = 100;
  static const int _maxPages = 10;

  final WgerApi api;
  final ExerciseDao dao;

  Stream<List<Exercise>> watchAll() => dao.watchAll();

  Future<Result<int>> refresh() async {
    try {
      final items = <Exercise>[];
      var offset = 0;

      for (var page = 0; page < _maxPages; page++) {
        final response = await api.getExercises(
          limit: _pageSize,
          offset: offset,
        );
        final cachedAt = DateTime.now();
        items.addAll(
          response.results.map((dto) => mapExercise(dto, cachedAt: cachedAt)),
        );
        if (response.next == null) {
          break;
        }
        offset += _pageSize;
      }

      await dao.upsertAll(items);
      return Success(items.length);
    } on DioException catch (error) {
      return Failure(
        'Could not reach wger. Showing cached exercises.',
        cause: error,
      );
    } catch (error) {
      return Failure('Could not refresh exercises.', cause: error);
    }
  }

  Future<Result<void>> toggleFavourite(Exercise exercise) async {
    try {
      await dao.setFavourite(exercise.id, value: !exercise.isFavourite);
      return const Success<void>(null);
    } catch (error) {
      return Failure('Could not update favourite.', cause: error);
    }
  }
}
