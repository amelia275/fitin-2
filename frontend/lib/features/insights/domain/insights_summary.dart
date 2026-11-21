/// Ringkasan Insight untuk satu periode (PRD §8.5).
///
/// Semua angka dihitung dari data nyata (closet + wear log), bukan konstanta.
library;

import 'package:fitin_app/features/closet/domain/closet_item.dart';

class InsightItem {
  const InsightItem({required this.item, required this.wears});

  final ClosetItem item;
  final int wears;
}

class InsightsSummary {
  const InsightsSummary({
    required this.looksWorn,
    required this.looksPrevious,
    required this.weeklyLooks,
    required this.wearsLogged,
    required this.wearsPrevious,
    required this.avgCostPerWear,
    required this.avgCostPrevious,
    required this.distinctItemsWorn,
    required this.totalItems,
    required this.mostWorn,
    required this.idleItems,
  });

  /// Jumlah hari berbeda dengan minimal satu log pemakaian dalam periode.
  /// MVP memakai satu look per hari (belum ada model `Look` di klien).
  final int looksWorn;
  final int looksPrevious;

  /// Empat bucket minggu terakhir, tua → baru.
  final List<int> weeklyLooks;
  final int wearsLogged;
  final int wearsPrevious;

  /// Rata-rata biaya per pakai (integer rupiah, dibulatkan).
  final int avgCostPerWear;
  final int avgCostPrevious;

  final int distinctItemsWorn;
  final int totalItems;
  final List<InsightItem> mostWorn;
  final List<ClosetItem> idleItems;

  bool get isEmpty => wearsLogged == 0;

  int get utilizationPercent =>
      totalItems == 0 ? 0 : (distinctItemsWorn * 100 / totalItems).round();

  /// Persentase perubahan CPW terhadap bulan lalu. Negatif = membaik.
  int get costTrendPercent {
    if (avgCostPrevious == 0) return 0;
    final change = ((avgCostPerWear - avgCostPrevious) / avgCostPrevious) * 100;
    return change.round();
  }

  int get lookDelta => looksWorn - looksPrevious;
}
