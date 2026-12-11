import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../di/providers.dart';
import '../../domain/workout.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_app_bar.dart';
import '../widgets/rest_timer_sheet.dart';
import 'workout_format.dart';

class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId});

  final int workoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(workoutDetailProvider(workoutId));
    final progress = ref.watch(workoutProgressProvider);
    final doneToday = progress.value?.isDoneToday(workoutId) ?? false;
    final weeklySessions = progress.value?.weeklySessions ?? 0;
    final workout = detail.value;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(workout?.summary.name ?? 'Workout'),
        actions: [
          SyncChip(active: workout != null),
          if (workout != null)
            IconButton(
              tooltip: 'Edit routine',
              onPressed: () => context.push('/workouts/$workoutId/edit'),
              icon: const Icon(Icons.edit_outlined),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _MissingWorkout(
          title: 'Could not read this routine',
          message: 'The local database returned an error.',
          onBack: () => context.pop(),
        ),
        data: (detail) {
          if (detail == null) {
            return _MissingWorkout(
              title: 'Routine not found',
              message: 'This routine may have been deleted.',
              onBack: () => context.pop(),
            );
          }
          return _Body(
            detail: detail,
            doneToday: doneToday,
            weeklySessions: weeklySessions,
            onToggleDone: () => _toggleDone(context, ref),
            onEdit: () => context.push('/workouts/$workoutId/edit'),
          );
        },
      ),
      bottomNavigationBar: workout == null
          ? null
          : _BottomBar(
              onStart: () {
                final first = workout.lines.isEmpty
                    ? null
                    : workout.lines.first.exerciseName;
                RestTimerSheet.show(context, exerciseName: first);
              },
            ),
    );
  }

  Future<void> _toggleDone(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(workoutRepositoryProvider)
        .toggleDoneToday(workoutId);
    if (!context.mounted) {
      return;
    }
    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.messageOrNull ?? 'Could not update completion.'),
        ),
      );
      return;
    }
    final done = result.valueOrNull ?? false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          done ? 'Marked done for today' : 'Removed today\'s completion',
        ),
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({
    required this.detail,
    required this.doneToday,
    required this.weeklySessions,
    required this.onToggleDone,
    required this.onEdit,
  });

  final WorkoutDetail detail;
  final bool doneToday;
  final int weeklySessions;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  final Map<int, Set<int>> _completedSets = <int, Set<int>>{};

  Set<int> _setsFor(int index) =>
      _completedSets.putIfAbsent(index, () => <int>{});

  void _toggleSet(int index, int set) {
    setState(() {
      final sets = _setsFor(index);
      if (!sets.add(set)) {
        sets.remove(set);
      }
    });
    RestTimerSheet.show(
      context,
      exerciseName: widget.detail.lines[index].exerciseName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final detail = widget.detail;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _RestTimerCard(
          onStart: () => RestTimerSheet.show(
            context,
            exerciseName: detail.lines.isEmpty
                ? null
                : detail.lines.first.exerciseName,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Set tracker',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${detail.lines.length} moves',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (detail.lines.isEmpty)
          _EmptyPlan(onEdit: widget.onEdit)
        else
          for (var index = 0; index < detail.lines.length; index++) ...[
            _ExerciseLineCard(
              line: detail.lines[index],
              index: index,
              completed: _setsFor(index),
              onSetTap: (set) => _toggleSet(index, set),
              onTimerTap: () => RestTimerSheet.show(
                context,
                exerciseName: detail.lines[index].exerciseName,
              ),
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 18),
        _RoutineSummary(
          detail: detail,
          doneToday: widget.doneToday,
          weeklySessions: widget.weeklySessions,
          onToggleDone: widget.onToggleDone,
          onEdit: widget.onEdit,
        ),
      ],
    );
  }
}

/// Routine name, weekly context, totals and the two session actions.
///
/// It sits below the timer and set tracker so the screen leads with the work.
class _RoutineSummary extends StatelessWidget {
  const _RoutineSummary({
    required this.detail,
    required this.doneToday,
    required this.weeklySessions,
    required this.onToggleDone,
    required this.onEdit,
  });

  final WorkoutDetail detail;
  final bool doneToday;
  final int weeklySessions;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final workout = detail.summary;
    final totalSets = detail.lines.fold<int>(0, (sum, line) => sum + line.sets);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    weekdayLabel(workout.weekday).toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$weeklySessions sessions this week',
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              workout.name,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (workout.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                workout.notes,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _HeaderStat(
                    value: '${detail.lines.length}',
                    label: 'MOVES',
                  ),
                ),
                _HeaderDivider(),
                Expanded(
                  child: _HeaderStat(value: '$totalSets', label: 'SETS'),
                ),
                _HeaderDivider(),
                Expanded(
                  child: _HeaderStat(value: '90s', label: 'REST'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit routine'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: doneToday
                      ? FilledButton.tonalIcon(
                          onPressed: onToggleDone,
                          icon: const Icon(Icons.check_circle, size: 18),
                          label: const Text('Completed today'),
                        )
                      : FilledButton.icon(
                          onPressed: onToggleDone,
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Done today'),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      label: '$value ${label.toLowerCase()}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: context.colors.divider);
  }
}

class _RestTimerCard extends StatelessWidget {
  const _RestTimerCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onStart,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.surfaceSunken,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.timer_outlined,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rest timer', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '90 seconds between sets · pause, reset or add 15s',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: onStart,
                child: const Text('Start'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseLineCard extends StatelessWidget {
  const _ExerciseLineCard({
    required this.line,
    required this.index,
    required this.completed,
    required this.onSetTap,
    required this.onTimerTap,
  });

  final WorkoutLine line;
  final int index;
  final Set<int> completed;
  final ValueChanged<int> onSetTap;
  final VoidCallback onTimerTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.exerciseName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${line.sets} sets × ${line.reps} reps',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Open rest timer',
                  onPressed: onTimerTap,
                  icon: Icon(
                    Icons.timer_outlined,
                    color: colors.textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var set = 0; set < line.sets; set++)
                  _SetBox(
                    number: set + 1,
                    reps: line.reps,
                    completed: completed.contains(set),
                    onTap: () => onSetTap(set),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One tappable set. Tapping marks it done and opens the rest timer.
class _SetBox extends StatelessWidget {
  const _SetBox({
    required this.number,
    required this.reps,
    required this.completed,
    required this.onTap,
  });

  final int number;
  final int reps;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Semantics(
      button: true,
      toggled: completed,
      label: 'Set $number, $reps reps${completed ? ', completed' : ''}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minWidth: 88, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: completed ? colors.successContainer : colors.surfaceSunken,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: completed ? colors.success : colors.divider,
              width: completed ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 16,
                color: completed ? colors.success : colors.textSecondary,
              ),
              const SizedBox(width: 7),
              Text(
                'Set $number · $reps',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: completed
                      ? colors.onSuccessContainer
                      : colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  const _EmptyPlan({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.playlist_add, size: 36, color: colors.textSecondary),
            const SizedBox(height: 10),
            Text(
              'No exercises in this routine',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Edit the routine to add movements from the library.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onEdit,
              child: const Text('Edit routine'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.canvas,
        border: Border(top: BorderSide(color: colors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start guided workout'),
            ),
          ),
        ),
      ),
    );
  }
}

class _MissingWorkout extends StatelessWidget {
  const _MissingWorkout({
    required this.title,
    required this.message,
    required this.onBack,
  });

  final String title;
  final String message;
  final VoidCallback onBack;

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
            Icon(Icons.event_busy, size: 48, color: colors.textSecondary),
            const SizedBox(height: 14),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(onPressed: onBack, child: const Text('Back')),
          ],
        ),
      ),
    );
  }
}
