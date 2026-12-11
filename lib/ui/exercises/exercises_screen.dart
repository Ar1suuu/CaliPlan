import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/brand_app_bar.dart';
import 'exercise_detail_screen.dart';
import 'exercise_feed_notifier.dart';
import 'widgets/exercise_card.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  late final TextEditingController _searchController;
  int? _selectedId;

  void _openExercise(int id, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = id);
      return;
    }
    context.push('/exercises/$id');
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(exerciseFeedProvider).query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exerciseFeedProvider);
    final notifier = ref.read(exerciseFeedProvider.notifier);

    ref.listen(exerciseFeedProvider.select((value) => value.notice), (
      previous,
      notice,
    ) {
      if (notice == null) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(notice)));
      notifier.dismissNotice();
    });

    return Scaffold(
      appBar: BrandAppBar(
        synced: state.exercises.isNotEmpty,
        onAvatarTap: () => context.go('/settings'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 700;
          final feed = RefreshIndicator(
            onRefresh: notifier.refresh,
            child: CustomScrollView(
              key: const PageStorageKey('exercise-feed'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _Hero(state: state, onSync: notifier.refresh),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: TextField(
                      controller: _searchController,
                      onChanged: notifier.setQuery,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search pull-ups, push-ups, levers...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: state.query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  notifier.setQuery('');
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: 12),
                  sliver: SliverToBoxAdapter(
                    child: _MuscleFilters(state: state),
                  ),
                ),
                ..._content(
                  context,
                  state,
                  notifier,
                  onOpen: (id) => _openExercise(id, wide: wide),
                ),
              ],
            ),
          );

          if (!wide) {
            return feed;
          }

          return Row(
            children: [
              Expanded(flex: 5, child: feed),
              VerticalDivider(width: 1, color: context.colors.divider),
              Expanded(
                flex: 4,
                child: _selectedId == null
                    ? const _SelectExercisePane()
                    : ExerciseDetailView(
                        exerciseId: _selectedId!,
                        embedded: true,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ExerciseFeedState state,
    ExerciseFeedNotifier notifier, {
    required ValueChanged<int> onOpen,
  }) {
    if (state.isLoading && state.exercises.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.exercises.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyFeed(
            message: state.error ?? 'No exercises cached yet.',
            onRefresh: notifier.refresh,
            isSyncing: state.isSyncing,
          ),
        ),
      ];
    }

    final grid = state.visible;

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  state.onlyFavourites ? 'Favourites' : 'Exercise library',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${grid.length}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: context.colors.textSecondary),
              ),
              const Spacer(),
              if (state.hasFilters)
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    notifier.clearFilters();
                  },
                  child: const Text('Clear'),
                ),
            ],
          ),
        ),
      ),
      if (grid.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
            child: Center(
              child: Text(
                state.onlyFavourites &&
                        state.debouncedQuery.isEmpty &&
                        state.muscle == null
                    ? 'No favourites yet. Tap the heart on an exercise to save it.'
                    : 'No exercises match this search.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.colors.textSecondary),
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.crossAxisExtent >= 700 ? 3 : 2;
              return SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: grid.length,
                itemBuilder: (context, index) {
                  final exercise = grid[index];
                  return ExerciseCard(
                    exercise: exercise,
                    onTap: () => onOpen(exercise.id),
                    onFavourite: () => notifier.toggleFavourite(exercise),
                  );
                },
              );
            },
          ),
        ),
    ];
  }
}

class _SelectExercisePane extends StatelessWidget {
  const _SelectExercisePane();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return ColoredBox(
      color: colors.canvas,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: 48,
                color: colors.textSecondary,
              ),
              const SizedBox(height: 14),
              Text(
                'Select an exercise',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pick a movement from the library to see its cues, muscles and '
                'starting prescription here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.state, required this.onSync});

  final ExerciseFeedState state;
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final synced = state.exercises.length;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.surfaceElevated, colors.surface],
          ),
          border: Border.all(color: colors.divider),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                Icons.sports_gymnastics,
                size: 150,
                color: colors.accent.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sports_gymnastics,
                        size: 20,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'CALISTHENICS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      if (synced > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '$synced exercises',
                          maxLines: 1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'MASTER YOUR\nBODYWEIGHT',
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Precision calisthenics progressions with real-time '
                    'hold cadence and form tracking.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: state.isSyncing ? null : onSync,
                        icon: state.isSyncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sync, size: 18),
                        label: Text(
                          state.isSyncing ? 'Syncing...' : 'Sync exercises',
                        ),
                      ),
                      Text(
                        'from wger',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MuscleFilters extends ConsumerWidget {
  const _MuscleFilters({required this.state});

  final ExerciseFeedState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muscles = state.muscleOptions.take(14).toList();
    if (state.exercises.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: muscles.length + 2,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return ChoiceChip(
              avatar: const Icon(Icons.favorite_border, size: 18),
              label: const Text('Favourites'),
              selected: state.onlyFavourites,
              showCheckmark: false,
              onSelected: (selected) => ref
                  .read(exerciseFeedProvider.notifier)
                  .setOnlyFavourites(selected),
            );
          }
          if (index == 1) {
            return ChoiceChip(
              label: const Text('All'),
              selected: state.muscle == null,
              showCheckmark: false,
              onSelected: (_) =>
                  ref.read(exerciseFeedProvider.notifier).setMuscle(null),
            );
          }
          final muscle = muscles[index - 2];
          return ChoiceChip(
            label: Text(muscle),
            selected: state.muscle == muscle,
            showCheckmark: false,
            onSelected: (selected) => ref
                .read(exerciseFeedProvider.notifier)
                .setMuscle(selected ? muscle : null),
          );
        },
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({
    required this.message,
    required this.onRefresh,
    required this.isSyncing,
  });

  final String message;
  final Future<void> Function() onRefresh;
  final bool isSyncing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.cloud_download_outlined,
              size: 48,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Exercise library is empty',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: isSyncing ? null : onRefresh,
            icon: isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            label: Text(isSyncing ? 'Syncing...' : 'Sync from wger'),
          ),
        ],
      ),
    );
  }
}
