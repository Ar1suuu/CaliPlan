import 'package:caliplan/data/local/app_database.dart';
import 'package:caliplan/di/providers.dart';
import 'package:caliplan/ui/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WidgetHarness {
  WidgetHarness({required this.database, required this.prefs});

  final AppDatabase database;
  final SharedPreferences prefs;
}

Future<WidgetHarness> createHarness(
  WidgetTester tester, {
  Future<void> Function(AppDatabase database)? seed,
  Map<String, Object> initialPrefs = const {},
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();
  if (seed != null) {
    await seed(database);
  }

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(database.close);
  });

  return WidgetHarness(database: database, prefs: prefs);
}

Widget wrapHarness(WidgetHarness harness, Widget child) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(harness.database),
      sharedPreferencesProvider.overrideWithValue(harness.prefs),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: child,
    ),
  );
}

/// Overrides for widgets that bring their own [MaterialApp], such as the app
/// root. Keeps the harness teardown and database lifecycle in one place.
Widget wrapHarnessScope(WidgetHarness harness, Widget child) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(harness.database),
      sharedPreferencesProvider.overrideWithValue(harness.prefs),
    ],
    child: child,
  );
}

Widget wrapHarnessRouter(WidgetHarness harness, RouterConfig<Object> router) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(harness.database),
      sharedPreferencesProvider.overrideWithValue(harness.prefs),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    ),
  );
}
