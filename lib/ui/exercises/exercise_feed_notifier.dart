import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/providers.dart';
import '../../domain/exercise.dart';
import '../settings/last_sync_notifier.dart';

/// Filter and sync state for the exercise feed.
class ExerciseFeedState {
  const ExerciseFeedState({
    this.exercises = const [],
    this.query = '',
    this.debouncedQuery = '',
    this.muscle,
    this.onlyFavourites = false,
    this.isLoading = true,
    this.isSyncing = false,
    this.error,
    this.notice,
  });

  final List<Exercise> exercises;
  final String query;
  final String debouncedQuery;
  final String? muscle;
  final bool onlyFavourites;
  final bool isLoading;
  final bool isSyncing;
  final String? error;
  final String? notice;

  List<Exercise> get visible {
    final needle = debouncedQuery.trim().toLowerCase();
    return exercises
        .where((exercise) {
          if (onlyFavourites && !exercise.isFavourite) {
            return false;
          }
          if (muscle != null && !exercise.hasMuscle(muscle!)) {
            return false;
          }
          if (needle.isEmpty) {
            return true;
          }
          return exercise.name.toLowerCase().contains(needle) ||
              exercise.category.toLowerCase().contains(needle) ||
              exercise.muscles.any(
                (item) => item.toLowerCase().contains(needle),
              );
        })
        .toList(growable: false);
  }

  List<String> get muscleOptions {
    final seen = <String>{};
    final muscles = <String>[];
    for (final exercise in exercises) {
      for (final muscle in exercise.muscles) {
        if (seen.add(muscle.toLowerCase())) {
          muscles.add(muscle);
        }
      }
    }
    muscles.sort();
    return muscles;
  }

  bool get hasFilters =>
      debouncedQuery.isNotEmpty || muscle != null || onlyFavourites;

  Exercise? get featured {
    for (final exercise in visible) {
      if (exercise.imageUrl != null) {
        return exercise;
      }
    }
    return visible.isEmpty ? null : visible.first;
  }

  List<Exercise> get gridItems {
    final first = featured;
    if (first == null) {
      return const [];
    }
    return visible.where((exercise) => exercise.id != first.id).toList();
  }

  ExerciseFeedState copyWith({
    List<Exercise>? exercises,
    String? query,
    String? debouncedQuery,
    String? muscle,
    bool clearMuscle = false,
    bool? onlyFavourites,
    bool? isLoading,
    bool? isSyncing,
    String? error,
    String? notice,
  }) {
    return ExerciseFeedState(
      exercises: exercises ?? this.exercises,
      query: query ?? this.query,
      debouncedQuery: debouncedQuery ?? this.debouncedQuery,
      muscle: clearMuscle ? null : (muscle ?? this.muscle),
      onlyFavourites: onlyFavourites ?? this.onlyFavourites,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      error: error,
      notice: notice,
    );
  }
}

final exerciseFeedProvider =
    NotifierProvider<ExerciseFeedNotifier, ExerciseFeedState>(
      ExerciseFeedNotifier.new,
      name: 'exerciseFeed',
    );

class ExerciseFeedNotifier extends Notifier<ExerciseFeedState> {
  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const Duration staleAfter = Duration(hours: 6);

  String _query = '';
  String _debouncedQuery = '';
  String? _muscle;
  bool _onlyFavourites = false;
  bool _isSyncing = false;
  String? _error;
  String? _notice;
  Timer? _debounce;
  bool _registeredDispose = false;

  @override
  ExerciseFeedState build() {
    final async = ref.watch(exerciseListProvider);
    if (!_registeredDispose) {
      _registeredDispose = true;
      ref.onDispose(() => _debounce?.cancel());
    }
    return ExerciseFeedState(
      exercises: async.value ?? const [],
      query: _query,
      debouncedQuery: _debouncedQuery,
      muscle: _muscle,
      onlyFavourites: _onlyFavourites,
      isLoading: async.isLoading,
      isSyncing: _isSyncing,
      error: async.hasError ? 'Could not read the exercise cache.' : _error,
      notice: _notice,
    );
  }

  void setQuery(String value) {
    _query = value;
    state = state.copyWith(query: value);
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      _debouncedQuery = value;
      state = state.copyWith(debouncedQuery: value);
    });
  }

  void setMuscle(String? value) {
    _muscle = value;
    state = state.copyWith(muscle: value, clearMuscle: value == null);
  }

  void setOnlyFavourites(bool value) {
    _onlyFavourites = value;
    state = state.copyWith(onlyFavourites: value);
  }

  void clearFilters() {
    _debounce?.cancel();
    _query = '';
    _debouncedQuery = '';
    _muscle = null;
    _onlyFavourites = false;
    state = state.copyWith(
      query: '',
      debouncedQuery: '',
      clearMuscle: true,
      onlyFavourites: false,
    );
  }

  Future<void> refresh() async {
    if (_isSyncing) {
      return;
    }
    _isSyncing = true;
    _error = null;
    _notice = null;
    state = state.copyWith(isSyncing: true, error: null, notice: null);

    final result = await ref.read(exerciseRepositoryProvider).refresh();

    _isSyncing = false;
    if (result.isSuccess) {
      ref.read(lastSyncProvider.notifier).markSynced();
      _notice = '${result.valueOrNull} exercises synced';
    } else {
      _error = result.messageOrNull;
    }
    state = state.copyWith(isSyncing: false, error: _error, notice: _notice);
  }

  Future<void> refreshIfStale() async {
    final last = ref.read(lastSyncProvider);
    if (last == null || DateTime.now().difference(last) < staleAfter) {
      return;
    }
    await refresh();
  }

  Future<void> toggleFavourite(Exercise exercise) async {
    final result = await ref
        .read(exerciseRepositoryProvider)
        .toggleFavourite(exercise);
    if (result.isFailure) {
      _error = result.messageOrNull;
      state = state.copyWith(error: _error);
    }
  }

  void dismissNotice() {
    _notice = null;
    state = state.copyWith(notice: null);
  }
}
