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
        title: const Text('Workout'),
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

class _Body extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final workout = detail.summary;
    final totalSets = detail.lines.fold<int>(0, (sum, line) => sum + line.sets);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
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
                        color: colors.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        weekdayLabel(workout.weekday).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.accentText,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$weeklySessions sessions this week',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.textSecondary,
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
        ),
        const SizedBox(height: 12),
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
            Text('Exercise plan', style: theme.textTheme.headlineSmall),
            const Spacer(),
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
          _EmptyPlan(onEdit: onEdit)
        else
          for (var index = 0; index < detail.lines.length; index++) ...[
            _ExerciseLineCard(
              line: detail.lines[index],
              index: index,
              onSetTap: () => RestTimerSheet.show(
                context,
                exerciseName: detail.lines[index].exerciseName,
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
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

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.accentText,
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
                  color: colors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.timer_outlined, color: colors.accentText),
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
    required this.onSetTap,
  });

  final WorkoutLine line;
  final int index;
  final VoidCallback onSetTap;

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
                      color: colors.accentText,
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
                  onPressed: onSetTap,
                  icon: Icon(
                    Icons.timer_outlined,
                    color: colors.accentText,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var set = 0; set < line.sets; set++)
                  ActionChip(
                    onPressed: onSetTap,
                    avatar: Icon(
                      Icons.check,
                      size: 14,
                      color: colors.textSecondary,
                    ),
                    label: Text('Set ${set + 1} · ${line.reps}'),
                  ),
              ],
            ),
          ],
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
            Icon(Icons.playlist_add, size: 36, color: colors.accent),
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
            Icon(Icons.event_busy, size: 48, color: colors.accent),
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
