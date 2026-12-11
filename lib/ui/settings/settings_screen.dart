import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../di/providers.dart';
import '../theme/app_colors.dart';
import '../widgets/brand_app_bar.dart';
import 'last_sync_notifier.dart';
import 'reminder_settings_notifier.dart';
import 'theme_mode_notifier.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

  Future<void> _syncNow() async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    final result = await ref.read(exerciseRepositoryProvider).refresh();
    if (!mounted) {
      return;
    }
    setState(() => _syncing = false);

    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.messageOrNull ?? 'Could not sync exercises.'),
        ),
      );
      return;
    }

    ref.read(lastSyncProvider.notifier).markSynced();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${result.valueOrNull} exercises synced')),
    );
  }

  Future<void> _pickReminderTime() async {
    final reminder = ref.read(reminderSettingsProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: reminder.time.hour,
        minute: reminder.time.minute,
      ),
    );
    if (picked == null) {
      return;
    }
    await ref.read(reminderSettingsProvider.notifier).setTime(picked);
  }

  Future<void> _toggleReminder(bool value) async {
    final granted = await ref
        .read(reminderSettingsProvider.notifier)
        .setEnabled(value);
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification permission is required for reminders.'),
        ),
      );
    }
  }

  Future<void> _sendTestNotification() async {
    final sent = await ref
        .read(reminderSchedulerProvider)
        .showTestNotification();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Test notification sent.'
              : 'Notification permission was denied.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final themeMode = ref.watch(themeModeProvider);
    final reminder = ref.watch(reminderSettingsProvider);
    final lastSync = ref.watch(lastSyncProvider);
    final exercises = ref.watch(exerciseListProvider);
    final cachedCount = exercises.value?.length ?? 0;
    final reminderTime = TimeOfDay(
      hour: reminder.time.hour,
      minute: reminder.time.minute,
    ).format(context);

    return Scaffold(
      appBar: BrandAppBar(synced: cachedCount > 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SettingsSection(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose light, dark or follow the system.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selection) {
                      ref
                          .read(themeModeProvider.notifier)
                          .setMode(selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(
            icon: Icons.notifications_none,
            title: 'Daily reminder',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Remind me to train'),
                  subtitle: Text(
                    reminder.enabled
                        ? 'Saved for $reminderTime on this device'
                        : 'Off',
                  ),
                  value: reminder.enabled,
                  onChanged: _toggleReminder,
                ),
                if (reminder.enabled) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('Reminder time'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          reminderTime,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: _pickReminderTime,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Send test notification'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _sendTestNotification,
                  ),
                ],
                Text(
                  'Saved for $reminderTime. Background delivery runs on '
                  'Android and iOS.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(
            icon: Icons.cloud_sync_outlined,
            title: 'Offline & sync',
            child: Column(
              children: [
                _InfoRow(label: 'Cached exercises', value: '$cachedCount'),
                _InfoRow(label: 'Last sync', value: _relative(lastSync)),
                _InfoRow(label: 'Storage', value: 'On-device SQLite'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _syncing ? null : _syncNow,
                    icon: _syncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync, size: 18),
                    label: Text(_syncing ? 'Syncing...' : 'Force sync now'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(
            icon: Icons.info_outline,
            title: 'About',
            child: Column(
              children: [
                _InfoRow(label: 'Version', value: AppConstants.version),
                _InfoRow(label: 'Exercise data', value: 'wger.de'),
                _InfoRow(
                  label: 'Built with',
                  value: 'Flutter · Riverpod · drift',
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: AppConstants.version,
                    ),
                    child: const Text('Open source licences'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'CaliPlan is an independent training planner. Exercise data and '
            'images come from wger.de and remain under their respective '
            'licences.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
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
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _relative(DateTime? value) {
  if (value == null) {
    return 'Never';
  }
  final difference = DateTime.now().difference(value);
  if (difference.inMinutes < 1) {
    return 'Just now';
  }
  if (difference.inHours < 1) {
    return '${difference.inMinutes}m ago';
  }
  if (difference.inDays < 1) {
    return '${difference.inHours}h ago';
  }
  return '${difference.inDays}d ago';
}
