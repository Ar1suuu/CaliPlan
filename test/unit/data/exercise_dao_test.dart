import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/data/local/daos/exercise_dao.dart';
import 'package:caliplan/domain/exercise.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise(int id, String name, {bool favourite = false}) {
  return Exercise(
    id: id,
    name: name,
    description: 'Description $id',
    category: 'Arms',
    muscles: const ['Biceps'],
    equipment: const ['Bodyweight'],
    cachedAt: DateTime(2026, 11, 30),
    isFavourite: favourite,
  );
}

void main() {
  late AppDatabase database;
  late ExerciseDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = ExerciseDao(database);
  });

  tearDown(() => database.close());

  group('ExerciseDao', () {
    test('upserts and reads exercises', () async {
      await dao.upsertAll([_exercise(1, 'Push-up'), _exercise(2, 'Pull-up')]);

      final items = await dao.watchAll().first;

      expect(items.map((item) => item.name), ['Pull-up', 'Push-up']);
      expect(items.every((item) => item.isFavourite), isFalse);
    });

    test('updates an existing row instead of duplicating it', () async {
      await dao.upsertAll([_exercise(1, 'Push-up')]);
      await dao.upsertAll([_exercise(1, 'Push-up (wall)')]);

      final items = await dao.watchAll().first;

      expect(items, hasLength(1));
      expect(items.single.name, 'Push-up (wall)');
    });

    test('toggles a favourite and streams the new state', () async {
      await dao.upsertAll([_exercise(1, 'Push-up')]);

      await dao.setFavourite(1, value: true);
      var items = await dao.watchAll().first;
      expect(items.single.isFavourite, isTrue);

      await dao.setFavourite(1, value: false);
      items = await dao.watchAll().first;
      expect(items.single.isFavourite, isFalse);
    });

    test('returns favourite ids', () async {
      await dao.upsertAll([_exercise(1, 'Push-up'), _exercise(2, 'Pull-up')]);
      await dao.setFavourite(2, value: true);

      expect(await dao.favouriteIds(), {2});
    });
  });
}
