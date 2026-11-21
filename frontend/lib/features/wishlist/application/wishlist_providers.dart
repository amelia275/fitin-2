import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/wishlist/data/wishlist_store.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Isi wishlist yang hidup: dimuat dari penyimpanan lokal, lalu diubah oleh
/// user (tambah, hapus, keep, beli).
final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, List<WishlistSave>>(
      WishlistNotifier.new,
    );

/// Versi sinkron untuk widget: list kosong selama data masih dimuat.
/// Pakai `wishlistLoadingProvider` untuk membedakan "memuat" dan "kosong".
///
/// Urutan selalu terbaru dulu (08: `NEWEST FIRST`).
final wishlistSavesProvider = Provider<List<WishlistSave>>((ref) {
  final saves = ref.watch(wishlistProvider).value ?? const <WishlistSave>[];
  final sorted = [...saves]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  return List<WishlistSave>.unmodifiable(sorted);
});

/// `true` selama isi wishlist belum selesai dibaca dari penyimpanan.
final wishlistLoadingProvider = Provider<bool>(
  (ref) => ref.watch(wishlistProvider).isLoading,
);

/// Angka 08: jumlah save, total nilai, dan sebaran verdict.
class WishlistStats {
  const WishlistStats({
    required this.count,
    required this.totalValue,
    required this.worthIt,
    required this.unchecked,
    required this.skip,
    required this.kept,
  });

  final int count;

  /// Integer rupiah, tanpa sen.
  final int totalValue;
  final int worthIt;
  final int unchecked;
  final int skip;

  /// Save yang di-`Keep it anyway` (tetap dihitung sebagai skip).
  final int kept;
}

final wishlistStatsProvider = Provider<WishlistStats>((ref) {
  final saves = ref.watch(wishlistSavesProvider);
  var total = 0;
  var worthIt = 0;
  var unchecked = 0;
  var skip = 0;
  var kept = 0;

  for (final save in saves) {
    total += save.price ?? 0;
    if (save.keptAnyway) kept++;
    switch (save.verdict) {
      case WishlistVerdict.worthIt:
        worthIt++;
      case WishlistVerdict.unchecked:
        unchecked++;
      case WishlistVerdict.skip:
        skip++;
    }
  }

  return WishlistStats(
    count: saves.length,
    totalValue: total,
    worthIt: worthIt,
    unchecked: unchecked,
    skip: skip,
    kept: kept,
  );
});
