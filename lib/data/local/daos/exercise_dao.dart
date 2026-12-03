import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/exercise.dart';
import '../app_database.dart';

part 'exercise_dao.g.dart';

@DriftAccessor(tables: [Exercises, Favourites])
class ExerciseDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseDaoMixin {
  ExerciseDao(super.db);

  Future<void> upsertAll(List<Exercise> items) async {
    if (items.isEmpty) {
      return;
    }
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        exercises,
        items.map(_companion).toList(growable: false),
      );
    });
  }

  Stream<List<Exercise>> watchAll() {
    final query = select(exercises).join([
      leftOuterJoin(favourites, favourites.exerciseId.equalsExp(exercises.id)),
    ])..orderBy([OrderingTerm.asc(exercises.name)]);

    return query.watch().map(
      (rows) => rows.map(_mapRow).toList(growable: false),
    );
  }

  Future<void> setFavourite(int exerciseId, {required bool value}) async {
    if (value) {
      await into(favourites).insertOnConflictUpdate(
        FavouritesCompanion.insert(exerciseId: Value(exerciseId)),
      );
    } else {
      await (delete(
        favourites,
      )..where((row) => row.exerciseId.equals(exerciseId))).go();
    }
  }

  Future<Set<int>> favouriteIds() async {
    final rows = await select(favourites).get();
    return rows.map((row) => row.exerciseId).toSet();
  }

  ExercisesCompanion _companion(Exercise exercise) {
    return ExercisesCompanion.insert(
      id: Value(exercise.id),
      name: exercise.name,
      cachedAt: exercise.cachedAt,
      description: Value(exercise.description),
      category: Value(exercise.category),
      muscles: Value(jsonEncode(exercise.muscles)),
      equipment: Value(jsonEncode(exercise.equipment)),
      imageUrl: Value(exercise.imageUrl),
    );
  }

  Exercise _mapRow(TypedResult row) {
    final data = row.readTable(exercises);
    final isFavourite = row.readTableOrNull(favourites) != null;
    return Exercise(
      id: data.id,
      name: data.name,
      description: data.description,
      category: data.category,
      muscles: _decodeList(data.muscles),
      equipment: _decodeList(data.equipment),
      imageUrl: data.imageUrl,
      cachedAt: data.cachedAt,
      isFavourite: isFavourite,
    );
  }

  List<String> _decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const [];
    }
    return decoded.whereType<String>().toList(growable: false);
  }
}
