import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../background/notification_service.dart';
import '../background/reminder_scheduler.dart';
import '../data/local/app_database.dart';
import '../data/local/daos/exercise_dao.dart';
import '../data/local/daos/workout_dao.dart';
import '../data/remote/wger_api.dart';
import '../data/repositories/exercise_repository.dart';
import '../data/repositories/workout_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/exercise.dart';
import '../domain/workout.dart';

/// Overridden in `main` after `SharedPreferences.getInstance()` resolves.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'Override sharedPreferencesProvider before creating the app.',
  );
}, name: 'sharedPreferences');

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(sharedPreferencesProvider));
}, name: 'settingsRepository');

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(FlutterLocalNotificationsPlugin());
}, name: 'notificationService');

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler(
    notifications: ref.watch(notificationServiceProvider),
  );
}, name: 'reminderScheduler');

/// Shared HTTP client: one base URL and timeouts for every wger call.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: wgerBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}, name: 'dio');

final wgerApiProvider = Provider<WgerApi>((ref) {
  return WgerApi(ref.watch(dioProvider));
}, name: 'wgerApi');

/// The single drift database for the app. Closing the provider closes the file.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open();
  ref.onDispose(database.close);
  return database;
}, name: 'appDatabase');

final exerciseDaoProvider = Provider<ExerciseDao>((ref) {
  return ExerciseDao(ref.watch(appDatabaseProvider));
}, name: 'exerciseDao');

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  return ExerciseRepository(
    api: ref.watch(wgerApiProvider),
    dao: ref.watch(exerciseDaoProvider),
  );
}, name: 'exerciseRepository');

/// The cached library, kept live as refreshes and favourites change it.
final exerciseListProvider = StreamProvider<List<Exercise>>((ref) {
  return ref.watch(exerciseRepositoryProvider).watchAll();
}, name: 'exerciseList');

/// One exercise from the cached list, kept live as favourites change.
final exerciseProvider = Provider.family<AsyncValue<Exercise?>, int>((ref, id) {
  return ref.watch(exerciseListProvider).whenData((items) {
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  });
}, name: 'exercise');

final workoutDaoProvider = Provider<WorkoutDao>((ref) {
  return WorkoutDao(ref.watch(appDatabaseProvider));
}, name: 'workoutDao');

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return WorkoutRepository(dao: ref.watch(workoutDaoProvider));
}, name: 'workoutRepository');

final workoutListProvider = StreamProvider<List<WorkoutSummary>>((ref) {
  return ref.watch(workoutRepositoryProvider).watchAll();
}, name: 'workoutList');

final workoutDetailProvider = StreamProvider.family<WorkoutDetail?, int>((
  ref,
  workoutId,
) {
  return ref.watch(workoutRepositoryProvider).watchDetail(workoutId);
}, name: 'workoutDetail');
