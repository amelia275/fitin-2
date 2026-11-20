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
    this.brand,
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

  /// Merek (opsional, PRD R-4.4).
  final String? brand;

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

  /// `true` bila foto berasal dari file di perangkat (hasil kamera),
  /// bukan aset bawaan aplikasi.
  bool get photoIsFile => !asset.startsWith('assets/');

  /// Bentuk yang disimpan di penyimpanan lokal (dan nanti dikirim ke API).
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'colorName': colorName,
    'colorHex': colorHex,
    'asset': asset,
    'status': status.name,
    'price': price,
    'addedAt': addedAt.toIso8601String(),
    'wearsCount': wearsCount,
    'wearsSinceWash': wearsSinceWash,
    'lastWorn': lastWorn?.toIso8601String(),
    'tint': tint,
    'brand': brand,
  };

  /// Toleran terhadap data lama: field yang hilang memakai nilai aman
  /// supaya satu baris rusak tidak membuat seluruh closet gagal dimuat.
  factory ClosetItem.fromJson(Map<String, Object?> json) {
    return ClosetItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: _enumByName(
        ClosetCategory.values,
        json['category'],
        ClosetCategory.tops,
      ),
      colorName: json['colorName'] as String? ?? '',
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFFEFE6DA,
      asset: json['asset'] as String? ?? '',
      status: _enumByName(ItemStatus.values, json['status'], ItemStatus.ready),
      price: (json['price'] as num?)?.toInt(),
      addedAt:
          _dateOrNull(json['addedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      wearsCount: (json['wearsCount'] as num?)?.toInt() ?? 0,
      wearsSinceWash: (json['wearsSinceWash'] as num?)?.toInt() ?? 0,
      lastWorn: _dateOrNull(json['lastWorn']),
      tint: (json['tint'] as num?)?.toInt(),
      brand: json['brand'] as String?,
    );
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  static DateTime? _dateOrNull(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  ClosetItem copyWith({
    String? id,
    String? name,
    ClosetCategory? category,
    String? colorName,
    int? colorHex,
    String? asset,
    ItemStatus? status,
    Object? price = _unset,
    DateTime? addedAt,
    int? wearsCount,
    int? wearsSinceWash,
    Object? lastWorn = _unset,
    Object? tint = _unset,
    Object? brand = _unset,
  }) {
    return ClosetItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      asset: asset ?? this.asset,
      status: status ?? this.status,
      price: identical(price, _unset) ? this.price : price as int?,
      addedAt: addedAt ?? this.addedAt,
      wearsCount: wearsCount ?? this.wearsCount,
      wearsSinceWash: wearsSinceWash ?? this.wearsSinceWash,
      lastWorn: identical(lastWorn, _unset)
          ? this.lastWorn
          : lastWorn as DateTime?,
      tint: identical(tint, _unset) ? this.tint : tint as int?,
      brand: identical(brand, _unset) ? this.brand : brand as String?,
    );
  }
}
