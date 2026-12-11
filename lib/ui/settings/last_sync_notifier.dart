import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/providers.dart';

final lastSyncProvider = NotifierProvider<LastSyncNotifier, DateTime?>(
  LastSyncNotifier.new,
  name: 'lastSync',
);

/// The last successful wger sync, persisted for the settings screen.
class LastSyncNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => ref.watch(settingsRepositoryProvider).lastSync;

  void markSynced() {
    final now = DateTime.now();
    state = now;
    unawaited(ref.read(settingsRepositoryProvider).setLastSync(now));
  }
}
