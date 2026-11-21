import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Seed wishlist awal: 3 save dengan total Rp 2.447.000 (keputusan D1).
///
/// Komposisi verdict: 1 worth it · 1 unchecked · 1 skip. Angka di UI tidak
/// diambil dari sini secara langsung — `wishlistStatsProvider` menghitung
/// ulang dari daftar, jadi hapus/beli/keep langsung mengubah Home & 08.
List<WishlistSave> seedWishlist({DateTime? now}) {
  final today = now ?? DateTime.now();
  DateTime saved(int daysAgo) => today.subtract(Duration(days: daysAgo));

  return [
    WishlistSave(
      id: 'wsh-01',
      name: 'Tan Leather Tote',
      category: ClosetCategory.bags,
      colorName: 'Tan',
      colorHex: 0xFFB98C63,
      asset: 'assets/images/save_leather_tote.png',
      price: 1249000,
      savedAt: saved(5),
      verdict: WishlistVerdict.worthIt,
      pairingCount: 6,
      pairingAssets: const [
        'assets/images/item_ivory_blouse.png',
        'assets/images/item_trousers.png',
        'assets/images/item_court_sneakers.png',
      ],
      closestMatchName: 'Everyday Tote',
      closestMatchAgeYears: 3,
      projectedCostPerWear: 6000,
      carriesPerWeek: 4,
    ),
    WishlistSave(
      id: 'wsh-02',
      name: 'Rose Pleated Trousers',
      category: ClosetCategory.bottoms,
      colorName: 'Rose',
      colorHex: 0xFFC98F86,
      asset: 'assets/images/item_rose_wideleg.png',
      price: 649000,
      savedAt: saved(7),
      verdict: WishlistVerdict.skip,
      closestMatchName: 'Rose Wide-Leg',
      closestMatchWornCount: 7,
      insteadPairingCount: 3,
      insteadAssets: const [
        'assets/images/item_ivory_blouse.png',
        'assets/images/item_court_sneakers.png',
        'assets/images/item_everyday_tote.png',
      ],
    ),
    WishlistSave(
      id: 'wsh-03',
      name: 'Cream Linen Blazer',
      category: ClosetCategory.outerwear,
      colorName: 'Cream',
      colorHex: 0xFFE8DCC8,
      asset: 'assets/images/save_linen_shirt.png',
      price: 549000,
      savedAt: saved(9),
      verdict: WishlistVerdict.unchecked,
    ),
  ];
}
