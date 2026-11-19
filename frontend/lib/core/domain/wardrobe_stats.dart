/// Angka status closet yang dipakai bersama Home, Closet, dan Stylist.
///
/// Invariant (keputusan D1): `ready + needsWash + inLaundry == total`.
/// Model ini murni (tanpa Flutter/l10n) supaya bisa dipakai lapisan data,
/// domain, maupun widget, dan gampang diganti hasil API nanti.
library;

class WardrobeStats {
  const WardrobeStats({
    required this.total,
    required this.ready,
    required this.needsWash,
    required this.inLaundry,
  });

  const WardrobeStats.empty()
    : total = 0,
      ready = 0,
      needsWash = 0,
      inLaundry = 0;

  final int total;
  final int ready;
  final int needsWash;
  final int inLaundry;

  bool get isEmpty => total == 0;

  bool get isConsistent => ready + needsWash + inLaundry == total;

  @override
  String toString() =>
      'WardrobeStats(total: $total, ready: $ready, '
      'needsWash: $needsWash, inLaundry: $inLaundry)';
}
