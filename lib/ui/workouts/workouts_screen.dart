import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../di/providers.dart';
import '../../domain/workout.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_app_bar.dart';
import 'workout_format.dart';

enum _WorkoutFilter { all, scheduled, custom }

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  _WorkoutFilter _filter = _WorkoutFilter.all;

  @override
  Widget build(BuildContext context) {
    final workouts = ref.watch(workoutListProvider);
    final exercises = ref.watch(exerciseListProvider);

    return Scaffold(
      appBar: BrandAppBar(
        synced: exercises.value?.isNotEmpty ?? false,
        onAvatarTap: () => context.go('/settings'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/workouts/new'),
        icon: const Icon(Icons.add),
        label: const Text('Create routine'),
      ),
      body: workouts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            _ErrorState(onRetry: () => ref.invalidate(workoutListProvider)),
        data: (items) {
          final visible = _applyFilter(items);

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(workoutListProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _FilterRow(
                  filter: _filter,
                  onChanged: (value) => setState(() => _filter = value),
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  _EmptyWorkouts(onCreate: () => context.push('/workouts/new'))
                else if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No routines match this filter.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.colors.textSecondary),
                    ),
                  )
                else
                  for (final workout in visible) ...[
                    _WorkoutCard(
                      workout: workout,
                      onOpen: () => context.push('/workouts/${workout.id}/edit'),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  List<WorkoutSummary> _applyFilter(List<WorkoutSummary> items) {
    switch (_filter) {
      case _WorkoutFilter.all:
        return items;
      case _WorkoutFilter.scheduled:
        return items.where((item) => item.weekday != null).toList();
      case _WorkoutFilter.custom:
        return items.where((item) => item.weekday == null).toList();
    }
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.filter, required this.onChanged});

  final _WorkoutFilter filter;
  final ValueChanged<_WorkoutFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FilterChip(
          label: 'All',
          selected: filter == _WorkoutFilter.all,
          onTap: () => onChanged(_WorkoutFilter.all),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Scheduled',
          selected: filter == _WorkoutFilter.scheduled,
          onTap: () => onChanged(_WorkoutFilter.scheduled),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Custom',
          selected: filter == _WorkoutFilter.custom,
          onTap: () => onChanged(_WorkoutFilter.custom),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.workout, required this.onOpen});

  final WorkoutSummary workout;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.surfaceSunken,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.fitness_center,
                      color: colors.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${weekdayLabel(workout.weekday)} · '
                          '${workout.exerciseCount} '
                          '${workout.exerciseCount == 1 ? 'exercise' : 'exercises'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (workout.notes.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  workout.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onOpen,
                      child: const Text('Preview'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onOpen,
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: const Text('Start flow'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyWorkouts extends StatelessWidget {
  const _EmptyWorkouts({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.event_note, size: 48, color: colors.accent),
          const SizedBox(height: 14),
          Text(
            'No routines yet',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Build a routine from the exercise library, then schedule it for '
            'a day of the week.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Create your first routine'),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: colors.error),
            const SizedBox(height: 12),
            Text(
              'Could not read routines',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The local database returned an error.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
