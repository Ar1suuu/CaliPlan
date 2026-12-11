import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'ui/exercises/exercise_feed_notifier.dart';
import 'ui/router/app_router.dart';
import 'ui/settings/theme_mode_notifier.dart';
import 'ui/theme/app_theme.dart';

/// Root widget: owns the router, both themes and the selected theme mode.
class CaliPlanApp extends ConsumerStatefulWidget {
  const CaliPlanApp({super.key});

  @override
  ConsumerState<CaliPlanApp> createState() => _CaliPlanAppState();
}

class _CaliPlanAppState extends ConsumerState<CaliPlanApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(exerciseFeedProvider.notifier).refreshIfStale();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
