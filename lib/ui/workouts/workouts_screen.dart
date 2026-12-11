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
    final progress = ref.watch(workoutProgressProvider);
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
          final weeklySessions = progress.value?.weeklySessions ?? 0;
          final doneToday = progress.value?.doneToday ?? const <int>{};

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(workoutListProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _MomentumCard(
                  weeklySessions: weeklySessions,
                  hasWorkouts: items.isNotEmpty,
                ),
                const SizedBox(height: 12),
                _WeekStrip(items: items, doneToday: doneToday),
                const SizedBox(height: 16),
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
                      _filter == _WorkoutFilter.custom
                          ? 'No custom routines yet. Create a routine and '
                                'leave the day on Any day.'
                          : 'No routines match this filter.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.colors.textSecondary),
                    ),
                  )
                else
                  for (final workout in visible) ...[
                    _WorkoutCard(
                      workout: workout,
                      doneToday: doneToday.contains(workout.id),
                      onOpen: () => context.push('/workouts/${workout.id}'),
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

class _MomentumCard extends StatelessWidget {
  const _MomentumCard({
    required this.weeklySessions,
    required this.hasWorkouts,
  });

  final int weeklySessions;
  final bool hasWorkouts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    const target = 5;
    final value = (weeklySessions / target).clamp(0.0, 1.0);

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
              right: -24,
              bottom: -30,
              child: Icon(
                Icons.local_fire_department_outlined,
                size: 120,
                color: colors.textPrimary.withValues(alpha: 0.04),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.insights_outlined,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Weekly momentum',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceSunken,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'THIS WEEK',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$weeklySessions',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            'of $target sessions',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasWorkouts ? '${(value * 100).round()}%' : 'Start',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    label: hasWorkouts
                        ? 'Weekly progress: $weeklySessions of $target sessions'
                        : 'Weekly progress: no sessions yet',
                    child: ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: colors.surfaceSunken,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    weeklySessions == 0
                        ? 'Complete a routine to start the week.'
                        : 'Every logged session counts, even a short one.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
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

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.items, required this.doneToday});

  final List<WorkoutSummary> items;
  final Set<int> doneToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final today = DateTime.now().weekday;
    final scheduledDays = items
        .map((item) => item.weekday)
        .whereType<int>()
        .toSet();
    final doneDays = items
        .where((item) => doneToday.contains(item.id))
        .map((item) => item.weekday)
        .whereType<int>()
        .toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'WEEK AT A GLANCE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                weekdayLabel(today),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.accentText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _DayTile(
                    day: day,
                    isToday: day == today,
                    isScheduled: scheduledDays.contains(day),
                    isDone: doneDays.contains(day),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.isToday,
    required this.isScheduled,
    required this.isDone,
  });

  final int day;
  final bool isToday;
  final bool isScheduled;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final active = isToday;
    final dotColor = isDone
        ? colors.success
        : isScheduled
        ? colors.textSecondary
        : Colors.transparent;

    return Semantics(
      label:
          '${weekdayNames[day - 1]}${isToday ? ', today' : ''}'
          '${isScheduled ? ', scheduled' : ''}${isDone ? ', completed' : ''}',
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? colors.surfaceElevated : colors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? colors.accent : colors.divider,
            width: active ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              weekdayShortLabel(day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: active ? colors.accentText : colors.textSecondary,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$day',
              style: theme.textTheme.titleMedium?.copyWith(
                color: active ? colors.accentText : colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.filter, required this.onChanged});

  final _WorkoutFilter filter;
  final ValueChanged<_WorkoutFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _FilterChip(
          label: 'All',
          selected: filter == _WorkoutFilter.all,
          onTap: () => onChanged(_WorkoutFilter.all),
        ),
        _FilterChip(
          label: 'Scheduled',
          selected: filter == _WorkoutFilter.scheduled,
          onTap: () => onChanged(_WorkoutFilter.scheduled),
        ),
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
  const _WorkoutCard({
    required this.workout,
    required this.doneToday,
    required this.onOpen,
  });

  final WorkoutSummary workout;
  final bool doneToday;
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
                      color: colors.textSecondary,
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
                  if (doneToday)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.successContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'DONE TODAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSuccessContainer,
                          letterSpacing: 0.6,
                        ),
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
          Icon(Icons.event_note, size: 48, color: colors.textSecondary),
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
