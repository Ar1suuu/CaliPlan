import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../di/providers.dart';
import '../../domain/exercise.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_app_bar.dart';
import 'exercise_links.dart';
import 'widgets/exercise_card.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final int exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercise = ref.watch(exerciseProvider(exerciseId)).value;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Exercise detail'),
        actions: [
          SyncChip(active: exercise != null),
          const SizedBox(width: 12),
        ],
      ),
      body: ExerciseDetailView(
        exerciseId: exerciseId,
        onBack: () => context.pop(),
      ),
    );
  }
}

/// The scrollable detail and its add-to-workout bar, without a [Scaffold].
///
/// Reused by the phone route and by the wide-screen two-pane layout.
class ExerciseDetailView extends ConsumerWidget {
  const ExerciseDetailView({
    super.key,
    required this.exerciseId,
    this.onBack,
    this.embedded = false,
  });

  final int exerciseId;
  final VoidCallback? onBack;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(exerciseProvider(exerciseId));
    final exercise = async.value;

    return Column(
      children: [
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => _MissingExercise(
              title: embedded ? 'Choose an exercise' : 'Could not read it',
              message: embedded
                  ? 'Select a movement from the library to see its details.'
                  : 'The local cache returned an error. Pull to refresh the feed.',
              onBack: onBack,
            ),
            data: (exercise) {
              if (exercise == null) {
                return _MissingExercise(
                  title: embedded ? 'Choose an exercise' : 'Exercise not found',
                  message: embedded
                      ? 'Select a movement from the library to see its details.'
                      : 'This exercise is not in the cache yet. Refresh the feed '
                            'and try again.',
                  onBack: onBack,
                );
              }
              return _ExerciseBody(exercise: exercise);
            },
          ),
        ),
        if (exercise != null)
          _BottomBar(
            exercise: exercise,
            onAdd: () => _addToWorkout(context, ref, exercise),
          ),
      ],
    );
  }
}

class _ExerciseBody extends ConsumerWidget {
  const _ExerciseBody({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final links = extractVideoLinks(exercise.description);
    final steps = _steps(stripVideoLinks(exercise.description));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _Hero(
          exercise: exercise,
          onFavourite: () => _toggleFavourite(context, ref, exercise),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.attribution, size: 14, color: colors.textSecondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Source: wger.de · Creative Commons',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(
              exercise.category,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _Label(text: 'Equipment'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item
                in exercise.equipment.isEmpty
                    ? const ['Bodyweight']
                    : exercise.equipment)
              _InfoChip(icon: Icons.fitness_center, label: item),
          ],
        ),
        const SizedBox(height: 18),
        _Label(text: 'Target muscles'),
        const SizedBox(height: 8),
        if (exercise.muscles.isEmpty)
          Text(
            'No muscle groups listed by wger.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final muscle in exercise.muscles)
                _InfoChip(label: muscle, dot: true),
            ],
          ),
        const SizedBox(height: 20),
        _SectionCard(
          icon: Icons.format_list_numbered,
          title: 'How to perform',
          child: steps.isEmpty
              ? Text(
                  'wger has no description for this exercise yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    for (var index = 0; index < steps.length; index++)
                      _StepRow(number: index + 1, text: steps[index]),
                  ],
                ),
        ),
        if (links.isNotEmpty) ...[
          const SizedBox(height: 12),
          _DemonstrationCard(links: links),
        ],
        const SizedBox(height: 12),
        _SectionCard(
          icon: Icons.timer_outlined,
          title: 'Starting prescription',
          caption: 'Used when you add this exercise to a routine.',
          child: Row(
            children: [
              Expanded(
                child: _Stat(value: '3', label: 'SETS'),
              ),
              _StatDivider(),
              Expanded(
                child: _Stat(value: '10', label: 'REPS'),
              ),
              _StatDivider(),
              Expanded(
                child: _Stat(value: '90s', label: 'REST'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          icon: Icons.tips_and_updates_outlined,
          title: 'Form cue',
          child: Text(
            _formCue(exercise, steps),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.exercise, required this.onFavourite});

  final Exercise exercise;
  final VoidCallback onFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: exerciseHeroTag(exercise.id),
              child: ExerciseImage(
                name: exercise.name,
                imageUrl: exercise.imageUrl,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.canvas.withValues(alpha: 0.05),
                    colors.canvas.withValues(alpha: 0.45),
                    colors.canvas.withValues(alpha: 0.95),
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                tooltip: exercise.isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: onFavourite,
                icon: AnimatedScale(
                  duration: const Duration(milliseconds: 180),
                  scale: exercise.isFavourite ? 1.18 : 1,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.surfaceSunken.withValues(alpha: 0.86),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      exercise.isFavourite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: exercise.isFavourite
                          ? colors.accentText
                          : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Pill(label: exercise.category),
                  const SizedBox(height: 8),
                  Text(
                    exercise.name,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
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

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.exercise, required this.onAdd});

  final Exercise exercise;
  final VoidCallback onAdd;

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
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add to workout'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.caption,
  });

  final IconData icon;
  final String title;
  final String? caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: colors.textSecondary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (caption != null) ...[
              const SizedBox(height: 6),
              Text(
                caption!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _DemonstrationCard extends StatelessWidget {
  const _DemonstrationCard({required this.links});

  final List<String> links;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.play_circle_outline,
      title: 'Demonstration',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < links.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _VideoLinkButton(
              url: links[index],
              label: links.length == 1
                  ? _watchLabel(links[index])
                  : 'Watch video ${index + 1}',
            ),
          ],
        ],
      ),
    );
  }

  String _watchLabel(String url) {
    final lower = url.toLowerCase();
    return lower.contains('youtube.com') || lower.contains('youtu.be')
        ? 'Watch on YouTube'
        : 'Watch video';
  }
}

class _VideoLinkButton extends StatelessWidget {
  const _VideoLinkButton({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text(label),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          url,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      _showFailure(context);
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (!opened && context.mounted) {
        _showFailure(context);
      }
    } catch (_) {
      if (context.mounted) {
        _showFailure(context);
      }
    }
  }

  void _showFailure(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the video link.')),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceSunken,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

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
          style: theme.textTheme.headlineMedium?.copyWith(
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
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: context.colors.divider);
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: context.colors.textSecondary, letterSpacing: 1),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceSunken.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colors.divider),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, this.icon, this.dot = false});

  final String label;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.textSecondary,
                shape: BoxShape.circle,
              ),
            )
          else if (icon != null)
            Icon(icon, size: 15, color: colors.textSecondary),
          const SizedBox(width: 7),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingExercise extends StatelessWidget {
  const _MissingExercise({
    required this.title,
    required this.message,
    this.onBack,
  });

  final String title;
  final String message;
  final VoidCallback? onBack;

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
            Icon(Icons.search_off, size: 48, color: colors.textSecondary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            if (onBack != null)
              OutlinedButton(
                onPressed: onBack,
                child: const Text('Back to feed'),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddToWorkoutSheet extends ConsumerStatefulWidget {
  const _AddToWorkoutSheet({required this.exercise});

  final Exercise exercise;

  @override
  ConsumerState<_AddToWorkoutSheet> createState() => _AddToWorkoutSheetState();
}

class _AddToWorkoutSheetState extends ConsumerState<_AddToWorkoutSheet> {
  int? _addingId;

  Future<void> _add(int workoutId, String name) async {
    setState(() => _addingId = workoutId);
    final result = await ref
        .read(workoutRepositoryProvider)
        .addExercise(workoutId: workoutId, exerciseId: widget.exercise.id);
    if (!mounted) {
      return;
    }
    if (result.isFailure) {
      setState(() => _addingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.messageOrNull ?? 'Could not add the exercise.'),
        ),
      );
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final workouts = ref.watch(workoutListProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add to workout', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              widget.exercise.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            workouts.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stack) => Text(
                'Could not read routines.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.error,
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'No routines yet. Create one first, then come back.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(context, ''),
                        icon: const Icon(Icons.add),
                        label: const Text('Create a routine'),
                      ),
                    ],
                  );
                }

                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final workout = items[index];
                      final isAdding = _addingId == workout.id;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: colors.surfaceSunken,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: colors.surfaceSunken,
                          child: Icon(
                            Icons.fitness_center,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                        title: Text(
                          workout.name,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${workout.exerciseCount} exercises'
                          '${workout.weekday == null ? '' : ' · ${_weekday(workout.weekday!)}'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        trailing: isAdding
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                Icons.add_circle_outline,
                                color: colors.textSecondary,
                              ),
                        onTap: _addingId == null
                            ? () => _add(workout.id, workout.name)
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _toggleFavourite(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise,
) async {
  final result = await ref
      .read(exerciseRepositoryProvider)
      .toggleFavourite(exercise);
  if (result.isFailure && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.messageOrNull ?? 'Could not update favourite.'),
      ),
    );
  }
}

Future<void> _addToWorkout(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise,
) async {
  final selection = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AddToWorkoutSheet(exercise: exercise),
  );
  if (selection == null || !context.mounted) {
    return;
  }
  if (selection.isEmpty) {
    context.push('/workouts/new');
    return;
  }
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Added to $selection')));
}

String _weekday(int day) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[(day - 1).clamp(0, 6)];
}

List<String> _steps(String description) {
  final normalized = description.trim();
  if (normalized.isEmpty) {
    return const [];
  }
  final paragraphs = normalized
      .split(RegExp(r'\n+'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
  final chunks = paragraphs.length > 1
      ? paragraphs
      : normalized.split(RegExp(r'(?<=[.!?])\s+'));
  final steps = <String>[];
  for (final chunk in chunks) {
    final text = chunk.trim();
    if (text.length < 12) {
      continue;
    }
    // A removed video URL often leaves a short lead-in such as
    // "As shown here:" behind. It is not a useful step.
    if (text.endsWith(':') && text.length < 48) {
      continue;
    }
    steps.add(text);
    if (steps.length == 8) {
      break;
    }
  }
  return steps;
}

String _formCue(Exercise exercise, List<String> steps) {
  if (steps.length > 1) {
    return 'Move slowly through the full range and keep the last rep as clean '
        'as the first. Use the ${exercise.muscles.isEmpty ? 'target' : exercise.muscles.first.toLowerCase()} '
        'muscles to control the descent.';
  }
  if (steps.isNotEmpty) {
    return steps.first;
  }
  return 'Start with a range you can control, then add reps before adding speed.';
}
