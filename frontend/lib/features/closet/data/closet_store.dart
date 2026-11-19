import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Satu sumber kebenaran untuk isi closet.
///
/// Semua layar membaca daftar ini (langsung atau lewat provider turunan),
/// jadi angka status, grid, dan "recently worn" di Home selalu sinkron.
class ClosetNotifier extends Notifier<List<ClosetItem>> {
  @override
  List<ClosetItem> build() => seedCloset();

  /// Item baru selalu muncul di posisi teratas (PRD R-3.7).
  void add(ClosetItem item) {
    state = [item, ...state];
  }

  void remove(String id) {
    state = [
      for (final item in state)
        if (item.id != id) item,
    ];
  }

  /// Mencatat pemakaian: wears +1, `wears_since_wash` +1, lalu status
  /// mengikuti ambang kategori (PRD §8.2). Item di laundry tidak berubah.
  void markWorn(String id, {DateTime? on}) {
    final at = on ?? DateTime.now();
    state = [
      for (final item in state)
        if (item.id == id) _afterWear(item, at) else item,
    ];
  }

  /// Kembali ke ready dan reset penghitung cuci (R-4.8).
  void markWashed(String id) => _setStatus(id, ItemStatus.ready, resetWash: true);

  void moveToLaundry(String id) => _setStatus(id, ItemStatus.inLaundry);

  void markReady(String id) => _setStatus(id, ItemStatus.ready, resetWash: true);

  void _setStatus(String id, ItemStatus status, {bool resetWash = false}) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(
            status: status,
            wearsSinceWash: resetWash ? 0 : item.wearsSinceWash,
          )
        else
          item,
    ];
  }

  ClosetItem _afterWear(ClosetItem item, DateTime at) {
    final nextWears = item.wearsCount + 1;
    final nextSince = item.wearsSinceWash + 1;
    final threshold = item.category.washThreshold;

    final status = item.isInLaundry
        ? ItemStatus.inLaundry
        : (threshold != null && nextSince >= threshold)
        ? ItemStatus.needsWash
        : ItemStatus.ready;

    return item.copyWith(
      wearsCount: nextWears,
      wearsSinceWash: nextSince,
      lastWorn: at,
      status: status,
    );
  }
}
