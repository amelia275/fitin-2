import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/domain/wardrobe_stats.dart';
import 'package:fitin_app/features/closet/data/closet_store.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Daftar item closet yang hidup. Ganti seed dengan hasil API nanti tanpa
/// mengubah widget — cukup ganti isi `build()`.
final closetProvider = NotifierProvider<ClosetNotifier, List<ClosetItem>>(
  ClosetNotifier.new,
);

/// Angka status dihitung ulang setiap daftar berubah (D1:
/// `ready + needsWash + inLaundry == total`).
final closetStatsProvider = Provider<WardrobeStats>((ref) {
  final items = ref.watch(closetProvider);
  var ready = 0;
  var needsWash = 0;
  var inLaundry = 0;

  for (final item in items) {
    switch (item.status) {
      case ItemStatus.ready:
        ready++;
      case ItemStatus.needsWash:
        needsWash++;
      case ItemStatus.inLaundry:
        inLaundry++;
    }
  }

  return WardrobeStats(
    total: items.length,
    ready: ready,
    needsWash: needsWash,
    inLaundry: inLaundry,
  );
});

/// Tiga item terakhir dipakai, untuk strip "Recently worn" di Home.
final recentClosetItemsProvider = Provider<List<ClosetItem>>((ref) {
  final worn = ref
      .watch(closetProvider)
      .where((item) => item.lastWorn != null)
      .toList()
    ..sort((a, b) => b.lastWorn!.compareTo(a.lastWorn!));

  return List<ClosetItem>.unmodifiable(worn.take(3));
});

/// Item per kategori, dipakai tab filter & ringkasan.
final closetByCategoryProvider = Provider<Map<ClosetCategory, int>>((ref) {
  final counts = {for (final c in ClosetCategory.values) c: 0};
  for (final item in ref.watch(closetProvider)) {
    counts[item.category] = counts[item.category]! + 1;
  }
  return counts;
});
