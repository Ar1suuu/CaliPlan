import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shared top bar: crossed-dumbbell mark, wordmark, sync chip and avatar.
class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({
    super.key,
    this.synced = true,
    this.trailing,
    this.onAvatarTap,
  });

  final bool synced;
  final Widget? trailing;
  final VoidCallback? onAvatarTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(Icons.fitness_center, color: colors.accent, size: 22),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'CALI'),
                  TextSpan(
                    text: 'PLAN',
                    style: TextStyle(color: colors.accent),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 10),
          SyncChip(active: synced),
        ],
      ),
      actions: [
        ?trailing,
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Profile and settings',
            onPressed: onAvatarTap,
            icon: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: colors.divider),
              ),
              child: Icon(
                Icons.person_outline,
                size: 18,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small capsule that reports whether the cached feed is in sync.
class SyncChip extends StatelessWidget {
  const SyncChip({super.key, this.active = true});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = active
        ? colors.successContainer
        : colors.warningContainer;
    final foreground = active
        ? colors.onSuccessContainer
        : colors.onWarningContainer;
    final dot = active ? colors.success : colors.warning;

    return Semantics(
      label: active ? 'Synced with wger' : 'Offline, showing cached data',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              active ? 'SYNCED' : 'OFFLINE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
