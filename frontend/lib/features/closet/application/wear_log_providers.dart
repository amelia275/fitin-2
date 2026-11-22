import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/network/api_repositories.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';

/// Riwayat wear. Di test/pratinjau diganti `MemoryWearLogRepository`.
final wearLogRepositoryProvider = Provider<WearLogRepository>(
  (ref) => ApiConfig.isRemote
      ? ApiWearLogRepository(ref.watch(apiClientProvider))
      : LocalWearLogRepository(),
);

class WearLogNotifier extends AsyncNotifier<List<WearLog>> {
  @override
  Future<List<WearLog>> build() => ref.watch(wearLogRepositoryProvider).load();

  List<WearLog> get _logs => state.value ?? const [];

  void log(WearLog log) {
    if (ApiConfig.isRemote) {
      unawaited(
        ref
            .read(apiActionsProvider)
            .logWear(log.itemId, log.wornAt)
            .catchError(
              (Object error) => debugPrint('Gagal mencatat wear: $error'),
            ),
      );
    }
    _commit([log, ..._logs]);
  }

  /// Dipakai saat item dihapus: riwayatnya ikut hilang (R-4.5).
  void removeForItem(String itemId) => _commit([
    for (final log in _logs)
      if (log.itemId != itemId) log,
  ]);

  void _commit(List<WearLog> next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  Future<void> _save(List<WearLog> logs) async {
    try {
      await ref.read(wearLogRepositoryProvider).save(logs);
    } catch (error) {
      debugPrint('Gagal menyimpan wear log: $error');
    }
  }
}

final wearLogProvider = AsyncNotifierProvider<WearLogNotifier, List<WearLog>>(
  WearLogNotifier.new,
);

/// Semua log milik satu item, terbaru lebih dulu.
final wearLogsForItemProvider = Provider.family<List<WearLog>, String>((
  ref,
  itemId,
) {
  final logs =
      ref
          .watch(wearLogProvider)
          .value
          ?.where((log) => log.itemId == itemId)
          .toList() ??
      const <WearLog>[];

  return List<WearLog>.unmodifiable(
    logs..sort((a, b) => b.wornAt.compareTo(a.wornAt)),
  );
});
