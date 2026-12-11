import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../di/providers.dart';
import '../../domain/exercise.dart';
import '../../domain/workout.dart';
import '../exercises/widgets/exercise_card.dart';
import '../theme/app_colors.dart';
import 'workout_format.dart';

class WorkoutFormScreen extends ConsumerStatefulWidget {
  const WorkoutFormScreen({super.key, this.workoutId});

  /// Null when creating a new workout.
  final int? workoutId;

  @override
  ConsumerState<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends ConsumerState<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final List<_SelectedLine> _lines = [];

  int? _weekday;
  bool _loading = false;
  bool _saving = false;
  bool _dirty = false;
  bool _showLineError = false;
  bool _notFound = false;

  bool get _isEditing => widget.workoutId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.workoutId;
    if (id != null) {
      _loading = true;
      _load(id);
    }
  }

  Future<void> _load(int id) async {
    try {
      final detail = await ref.read(workoutDetailProvider(id).future);
      if (!mounted) {
        return;
      }
      if (detail == null) {
        setState(() {
          _loading = false;
          _notFound = true;
        });
        return;
      }
      final exercises = ref.read(exerciseListProvider).value ?? const [];
      setState(() {
        _nameController.text = detail.summary.name;
        _notesController.text = detail.summary.notes;
        _weekday = detail.summary.weekday;
        _lines
          ..clear()
          ..addAll(
            detail.lines.map(
              (line) => _SelectedLine(
                exercise: _exerciseFor(line, exercises),
                sets: line.sets,
                reps: line.reps,
              ),
            ),
          );
        _loading = false;
        _dirty = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _notFound = true;
        });
      }
    }
  }

  Exercise _exerciseFor(WorkoutLine line, List<Exercise> exercises) {
    for (final exercise in exercises) {
      if (exercise.id == line.exerciseId) {
        return exercise;
      }
    }
    return Exercise(
      id: line.exerciseId,
      name: line.exerciseName,
      description: '',
      category: 'Cached',
      muscles: const [],
      equipment: const [],
      imageUrl: line.imageUrl,
      cachedAt: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) {
      setState(() => _dirty = true);
    }
  }

  Future<void> _addExercise() async {
    final exercise = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _ExercisePickerSheet(),
    );
    if (exercise == null || !mounted) {
      return;
    }
    setState(() {
      _lines.add(_SelectedLine(exercise: exercise));
      _dirty = true;
      _showLineError = false;
    });
  }

  void _removeLine(int index) {
    setState(() {
      _lines.removeAt(index);
      _dirty = true;
    });
  }

  void _changeSets(int index, int delta) {
    final line = _lines[index];
    final next = (line.sets + delta).clamp(1, 20);
    if (next == line.sets) {
      return;
    }
    setState(() {
      line.sets = next;
      _dirty = true;
    });
  }

  void _changeReps(int index, int delta) {
    final line = _lines[index];
    final next = (line.reps + delta).clamp(1, 100);
    if (next == line.reps) {
      return;
    }
    setState(() {
      line.reps = next;
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (_lines.isEmpty) {
      setState(() => _showLineError = true);
      return;
    }
    if (!formValid || _saving) {
      return;
    }

    setState(() => _saving = true);
    final draft = WorkoutDraft(
      id: widget.workoutId,
      name: _nameController.text.trim(),
      weekday: _weekday,
      notes: _notesController.text.trim(),
      lines: [
        for (var index = 0; index < _lines.length; index++)
          WorkoutLineDraft(
            exerciseId: _lines[index].exercise.id,
            sets: _lines[index].sets,
            reps: _lines[index].reps,
            position: index,
          ),
      ],
    );

    final result = await ref.read(workoutRepositoryProvider).save(draft);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.messageOrNull ?? 'Could not save the routine.'),
        ),
      );
      return;
    }

    _dirty = false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Routine updated' : 'Routine created'),
      ),
    );
    context.pop();
  }

  Future<void> _delete() async {
    final id = widget.workoutId;
    if (id == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete routine?'),
        content: const Text(
          'This removes the routine and its exercise list. Completed sessions '
          'are removed too.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final result = await ref.read(workoutRepositoryProvider).delete(id);
    if (!mounted) {
      return;
    }
    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.messageOrNull ?? 'Could not delete the routine.',
          ),
        ),
      );
      return;
    }
    _dirty = false;
    context.go('/workouts');
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this routine will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(_isEditing ? 'Edit routine' : 'New routine'),
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: 'Delete routine',
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline),
              ),
            const SizedBox(width: 4),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _notFound
            ? _NotFound(onBack: () => context.go('/workouts'))
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    _SectionCard(
                      icon: Icons.edit_note,
                      title: 'Routine details',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Routine name',
                              hintText: 'Push day, Pull day, Morning flow...',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Give the routine a name.';
                              }
                              return null;
                            },
                            onChanged: (_) => _markDirty(),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'SCHEDULED DAY',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Leave it on Any day for a custom routine that is '
                            'not tied to a weekday.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              ChoiceChip(
                                label: const Text('Any day'),
                                selected: _weekday == null,
                                showCheckmark: false,
                                onSelected: (_) {
                                  setState(() => _weekday = null);
                                  _markDirty();
                                },
                              ),
                              for (var day = 1; day <= 7; day++)
                                ChoiceChip(
                                  label: Text(weekdayShortNames[day - 1]),
                                  selected: _weekday == day,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    setState(() => _weekday = day);
                                    _markDirty();
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              hintText: 'Warm up, focus cues, tempo...',
                              alignLabelWithHint: true,
                            ),
                            onChanged: (_) => _markDirty(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      icon: Icons.fitness_center,
                      title: 'Exercises',
                      caption: _lines.isEmpty
                          ? 'Add at least one movement to save.'
                          : '${_lines.length} selected',
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < _lines.length;
                            index++
                          ) ...[
                            _SelectedLineCard(
                              line: _lines[index],
                              onRemove: () => _removeLine(index),
                              onSetsMinus: () => _changeSets(index, -1),
                              onSetsPlus: () => _changeSets(index, 1),
                              onRepsMinus: () => _changeReps(index, -1),
                              onRepsPlus: () => _changeReps(index, 1),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (_showLineError && _lines.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Add at least one exercise before saving.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.error,
                                ),
                              ),
                            ),
                          OutlinedButton.icon(
                            onPressed: _addExercise,
                            icon: const Icon(Icons.add),
                            label: const Text('Add exercise'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: _loading || _notFound
            ? null
            : DecoratedBox(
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
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Save changes' : 'Create routine',
                              ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _SelectedLine {
  _SelectedLine({required this.exercise, this.sets = 3, this.reps = 10});

  final Exercise exercise;
  int sets;
  int reps;
}

class _SelectedLineCard extends StatelessWidget {
  const _SelectedLineCard({
    required this.line,
    required this.onRemove,
    required this.onSetsMinus,
    required this.onSetsPlus,
    required this.onRepsMinus,
    required this.onRepsPlus,
  });

  final _SelectedLine line;
  final VoidCallback onRemove;
  final VoidCallback onSetsMinus;
  final VoidCallback onSetsPlus;
  final VoidCallback onRepsMinus;
  final VoidCallback onRepsPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: ExerciseImage(
                    name: line.exercise.name,
                    imageUrl: line.exercise.imageUrl,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.exercise.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      line.exercise.category,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove ${line.exercise.name}',
                onPressed: onRemove,
                icon: Icon(Icons.close, color: colors.textSecondary, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: 'SETS',
                  value: line.sets,
                  onMinus: onSetsMinus,
                  onPlus: onSetsPlus,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stepper(
                  label: 'REPS',
                  value: line.reps,
                  onMinus: onRepsMinus,
                  onPlus: onRepsPlus,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _StepButton(
                tooltip: 'Decrease $label',
                icon: Icons.remove,
                onPressed: onMinus,
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$value',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              _StepButton(
                tooltip: 'Increase $label',
                icon: Icons.add,
                onPressed: onPlus,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: colors.surfaceSunken,
          foregroundColor: colors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(icon, size: 20),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ExercisePickerSheet extends ConsumerStatefulWidget {
  const _ExercisePickerSheet();

  @override
  ConsumerState<_ExercisePickerSheet> createState() =>
      _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends ConsumerState<_ExercisePickerSheet> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final exercises = ref.watch(exerciseListProvider);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add exercise', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              autofocus: false,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search the library',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: exercises.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text(
                    'Could not read the exercise cache.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
                data: (items) {
                  final needle = _query.trim().toLowerCase();
                  final visible = items.where((exercise) {
                    if (needle.isEmpty) {
                      return true;
                    }
                    return exercise.name.toLowerCase().contains(needle) ||
                        exercise.category.toLowerCase().contains(needle) ||
                        exercise.muscles.any(
                          (muscle) => muscle.toLowerCase().contains(needle),
                        );
                  }).toList();

                  if (visible.isEmpty) {
                    return Center(
                      child: Text(
                        items.isEmpty
                            ? 'No exercises cached. Sync the library first.'
                            : 'No exercises match this search.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final exercise = visible[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: colors.surfaceSunken,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: ExerciseImage(
                              name: exercise.name,
                              imageUrl: exercise.imageUrl,
                            ),
                          ),
                        ),
                        title: Text(
                          exercise.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          exercise.muscles.isEmpty
                              ? exercise.category
                              : exercise.muscles.take(2).join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Icon(
                          Icons.add_circle_outline,
                          color: colors.textSecondary,
                        ),
                        onTap: () => Navigator.pop(context, exercise),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onBack});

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
            Text('Routine not found', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'It may have been deleted.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onBack,
              child: const Text('Back to workouts'),
            ),
          ],
        ),
      ),
    );
  }
}
