import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Countdown sheet used between sets.
class RestTimerSheet extends StatefulWidget {
  const RestTimerSheet({
    super.key,
    this.initialSeconds = 90,
    this.exerciseName,
  });

  final int initialSeconds;
  final String? exerciseName;

  static Future<void> show(
    BuildContext context, {
    int seconds = 90,
    String? exerciseName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          RestTimerSheet(initialSeconds: seconds, exerciseName: exerciseName),
    );
  }

  @override
  State<RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<RestTimerSheet> {
  late int _remaining;
  late int _total;
  Timer? _timer;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _total = widget.initialSeconds;
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _running = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        } else {
          timer.cancel();
          _running = false;
        }
      });
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_remaining == 0) {
      _remaining = _total;
    }
    _start();
    setState(() {});
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _total;
      _running = true;
    });
    _start();
  }

  void _addSeconds(int seconds) {
    setState(() {
      _total += seconds;
      _remaining += seconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final progress = _total == 0 ? 0.0 : _remaining / _total;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.surfaceSunken,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.timer_outlined,
                    size: 19,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rest timer', style: theme.textTheme.titleMedium),
                      if (widget.exerciseName != null)
                        Text(
                          widget.exerciseName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close rest timer',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: Semantics(
                liveRegion: true,
                label: _remaining == 0
                    ? 'Rest complete'
                    : '${_remaining ~/ 60} minutes ${_remaining % 60} seconds remaining',
                child: SizedBox(
                  width: 190,
                  height: 190,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.surfaceSunken,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _format(_remaining),
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _remaining == 0
                                  ? 'REST COMPLETE'
                                  : _running
                                  ? 'RESTING'
                                  : 'PAUSED',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: _remaining == 0
                                    ? colors.success
                                    : colors.textSecondary,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggle,
                    icon: Icon(
                      _running ? Icons.pause : Icons.play_arrow,
                      size: 18,
                    ),
                    label: Text(_running ? 'Pause' : 'Resume'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _addSeconds(15),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('15s'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Reset rest timer',
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Default rest is 90 seconds. Adjust it to match the set you '
              'just finished.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _format(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  return '$minutes:${rest.toString().padLeft(2, '0')}';
}
