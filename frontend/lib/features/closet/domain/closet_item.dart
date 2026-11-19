/// Model satu potong pakaian di closet.
///
/// Semua angka di layar Closet & Home dihitung dari daftar item ini
/// (lihat `closet_store.dart`), bukan konstanta.
library;

/// Status ketersediaan (PRD §8.2).
enum ItemStatus { ready, needsWash, inLaundry }

/// Kategori mengikuti PRD: Tops/Bottoms/Outerwear/Shoes/Bags.
enum ClosetCategory {
  tops,
  bottoms,
  shoes,
  bags,
  outerwear;

  /// Ambang `wears_since_wash` sebelum item dianggap perlu dicuci.
  /// `null` = kategori yang tidak pernah otomatis "needs wash" (Bags).
  int? get washThreshold => switch (this) {
    ClosetCategory.tops => 1,
    ClosetCategory.bottoms => 3,
    ClosetCategory.shoes => 6,
    ClosetCategory.outerwear => 8,
    ClosetCategory.bags => null,
  };

  /// Baseline proyeksi wear per tahun untuk wishlist checker (PRD §8.4).
  int get projectedWearsPerYear => switch (this) {
    ClosetCategory.tops => 40,
    ClosetCategory.bottoms => 12,
    ClosetCategory.shoes => 60,
    ClosetCategory.outerwear => 8,
    ClosetCategory.bags => 190,
  };
}

const _unset = Object();

class ClosetItem {
  const ClosetItem({
    required this.id,
    required this.name,
    required this.category,
    required this.colorName,
    required this.colorHex,
    required this.asset,
    required this.status,
    required this.price,
    required this.addedAt,
    this.wearsCount = 0,
    this.wearsSinceWash = 0,
    this.lastWorn,
    this.tint,
  });

  final String id;
  final String name;
  final ClosetCategory category;

  /// Nama warna hasil deteksi server (nanti). Contoh: `Ivory`.
  final String colorName;

  /// ARGB, mis. `0xFFEFE6DA`. Dipakai untuk swatch & tint foto mock.
  final int colorHex;

  /// Foto privat di server; untuk sekarang aset lokal.
  final String asset;

  final ItemStatus status;

  /// Integer rupiah, tanpa sen. `null` = harga belum diisi.
  final int? price;

  final DateTime addedAt;
  final int wearsCount;

  /// Jumlah pemakaian sejak terakhir dicuci (dasar aturan cuci).
  final int wearsSinceWash;

  final DateTime? lastWorn;

  /// Tint opsional untuk variasi foto mock. `null` = foto asli Figma.
  final int? tint;

  bool get isReady => status == ItemStatus.ready;
  bool get needsWash => status == ItemStatus.needsWash;
  bool get isInLaundry => status == ItemStatus.inLaundry;

  /// PRD §8.1: `price / max(wears, 1)`, dibulatkan ke ribuan.
  int? get costPerWear {
    final value = price;
    if (value == null) return null;
    final wears = wearsCount < 1 ? 1 : wearsCount;
    return ((value / wears) / 1000).round() * 1000;
  }

  /// `true` bila CPW masih sama dengan harga penuh (belum pernah dipakai).
  bool get startsAtFullPrice => wearsCount == 0;

  ClosetItem copyWith({
    String? id,
    String? name,
    ClosetCategory? category,
    String? colorName,
    int? colorHex,
    String? asset,
    ItemStatus? status,
    int? price,
    DateTime? addedAt,
    int? wearsCount,
    int? wearsSinceWash,
    Object? lastWorn = _unset,
    Object? tint = _unset,
  }) {
    return ClosetItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      asset: asset ?? this.asset,
      status: status ?? this.status,
      price: price ?? this.price,
      addedAt: addedAt ?? this.addedAt,
      wearsCount: wearsCount ?? this.wearsCount,
      wearsSinceWash: wearsSinceWash ?? this.wearsSinceWash,
      lastWorn: identical(lastWorn, _unset)
          ? this.lastWorn
          : lastWorn as DateTime?,
      tint: identical(tint, _unset) ? this.tint : tint as int?,
    );
  }
}
