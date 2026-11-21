/// Model satu item yang disimpan di wishlist.
///
/// Verdict & alasan dihitung server (PRD §8.3) lalu disimpan sebagai data
/// siap tampil. Model ini sengaja bebas Flutter supaya repository bisa
/// diganti dari penyimpanan lokal ke API tanpa mengubah widget.
library;

import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Hasil pemeriksaan wishlist (PRD §8.3).
enum WishlistVerdict {
  /// Bukan duplikat, pairing cukup, proyeksi CPW wajar.
  worthIt,

  /// Butuh keputusan user (data belum cukup).
  unchecked,

  /// Terlalu mirip item yang sudah dimiliki.
  skip,
}

/// Filter daftar 08/08e.
enum WishlistFilter {
  all,
  worthIt,
  unchecked,
  skip;

  bool matches(WishlistSave save) => switch (this) {
    WishlistFilter.all => true,
    WishlistFilter.worthIt => save.verdict == WishlistVerdict.worthIt,
    WishlistFilter.unchecked => save.verdict == WishlistVerdict.unchecked,
    WishlistFilter.skip => save.verdict == WishlistVerdict.skip,
  };
}

const _unset = Object();

class WishlistSave {
  const WishlistSave({
    required this.id,
    required this.name,
    required this.category,
    required this.colorName,
    required this.colorHex,
    required this.asset,
    required this.price,
    required this.savedAt,
    required this.verdict,
    this.keptAnyway = false,
    this.pairingCount = 0,
    this.pairingAssets = const [],
    this.closestMatchName,
    this.closestMatchWornCount,
    this.closestMatchAgeYears,
    this.projectedCostPerWear,
    this.carriesPerWeek,
    this.insteadPairingCount = 0,
    this.insteadAssets = const [],
    this.sourceUrl,
    this.note,
  });

  final String id;
  final String name;
  final ClosetCategory category;

  /// Nama warna hasil deteksi server (dipakai saat item dibeli).
  final String colorName;

  /// ARGB, mis. `0xFFB98C63`.
  final int colorHex;

  /// Foto privat di server; untuk sekarang aset lokal.
  final String asset;

  /// Integer rupiah, tanpa sen. `null` = harga belum diisi.
  final int? price;

  final DateTime savedAt;
  final WishlistVerdict verdict;

  /// `Keep it anyway` (08j): verdict tetap, tapi tidak pernah ditandai skip
  /// lagi (PRD R-6.6).
  final bool keptAnyway;

  // ── Bukti untuk layar detail (PRD §8.3 poin 6) ────────────────────────
  /// Jumlah item milik user yang harmonis dengan save ini.
  final int pairingCount;

  /// Tiga foto pairing pertama untuk 08a.
  final List<String> pairingAssets;

  /// Item terdekat di closet, mis. `Everyday Tote`.
  final String? closestMatchName;

  /// Berapa kali item terdekat dipakai (08f/08j).
  final int? closestMatchWornCount;

  /// Umur item terdekat dalam tahun (08a).
  final int? closestMatchAgeYears;

  /// Proyeksi `price / projected_wears_per_year`, dibulatkan ke ribuan.
  final int? projectedCostPerWear;

  /// Frekuensi pakai per minggu untuk copy `4 carries a week`.
  final int? carriesPerWeek;

  /// Jumlah paduan yang sudah dimiliki (08f).
  final int insteadPairingCount;
  final List<String> insteadAssets;

  /// URL asal bila save berasal dari link (08g).
  final String? sourceUrl;

  /// Catatan opsional dari user.
  final String? note;

  bool get isWorthIt => verdict == WishlistVerdict.worthIt;
  bool get isUnchecked => verdict == WishlistVerdict.unchecked;
  bool get isSkip => verdict == WishlistVerdict.skip;

  /// Label pill mengikuti keputusan user: `KEPT BY YOU` menimpa `SKIP`.
  bool get showsKept => keptAnyway && verdict == WishlistVerdict.skip;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'colorName': colorName,
    'colorHex': colorHex,
    'asset': asset,
    'price': price,
    'savedAt': savedAt.toIso8601String(),
    'verdict': verdict.name,
    'keptAnyway': keptAnyway,
    'pairingCount': pairingCount,
    'pairingAssets': pairingAssets,
    'closestMatchName': closestMatchName,
    'closestMatchWornCount': closestMatchWornCount,
    'closestMatchAgeYears': closestMatchAgeYears,
    'projectedCostPerWear': projectedCostPerWear,
    'carriesPerWeek': carriesPerWeek,
    'insteadPairingCount': insteadPairingCount,
    'insteadAssets': insteadAssets,
    'sourceUrl': sourceUrl,
    'note': note,
  };

  /// Toleran terhadap data lama: satu field rusak tidak membuat seluruh
  /// wishlist gagal dimuat.
  factory WishlistSave.fromJson(Map<String, Object?> json) {
    return WishlistSave(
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
      price: (json['price'] as num?)?.toInt(),
      savedAt:
          _dateOrNull(json['savedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      verdict: _enumByName(
        WishlistVerdict.values,
        json['verdict'],
        WishlistVerdict.unchecked,
      ),
      keptAnyway: json['keptAnyway'] as bool? ?? false,
      pairingCount: (json['pairingCount'] as num?)?.toInt() ?? 0,
      pairingAssets: _stringList(json['pairingAssets']),
      closestMatchName: json['closestMatchName'] as String?,
      closestMatchWornCount: (json['closestMatchWornCount'] as num?)?.toInt(),
      closestMatchAgeYears: (json['closestMatchAgeYears'] as num?)?.toInt(),
      projectedCostPerWear: (json['projectedCostPerWear'] as num?)?.toInt(),
      carriesPerWeek: (json['carriesPerWeek'] as num?)?.toInt(),
      insteadPairingCount: (json['insteadPairingCount'] as num?)?.toInt() ?? 0,
      insteadAssets: _stringList(json['insteadAssets']),
      sourceUrl: json['sourceUrl'] as String?,
      note: json['note'] as String?,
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

  static List<String> _stringList(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final value in raw)
        if (value is String) value,
    ];
  }

  WishlistSave copyWith({
    String? id,
    String? name,
    ClosetCategory? category,
    String? colorName,
    int? colorHex,
    String? asset,
    Object? price = _unset,
    DateTime? savedAt,
    WishlistVerdict? verdict,
    bool? keptAnyway,
    int? pairingCount,
    List<String>? pairingAssets,
    Object? closestMatchName = _unset,
    Object? closestMatchWornCount = _unset,
    Object? closestMatchAgeYears = _unset,
    Object? projectedCostPerWear = _unset,
    Object? carriesPerWeek = _unset,
    int? insteadPairingCount,
    List<String>? insteadAssets,
    Object? sourceUrl = _unset,
    Object? note = _unset,
  }) {
    return WishlistSave(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      asset: asset ?? this.asset,
      price: identical(price, _unset) ? this.price : price as int?,
      savedAt: savedAt ?? this.savedAt,
      verdict: verdict ?? this.verdict,
      keptAnyway: keptAnyway ?? this.keptAnyway,
      pairingCount: pairingCount ?? this.pairingCount,
      pairingAssets: pairingAssets ?? this.pairingAssets,
      closestMatchName: identical(closestMatchName, _unset)
          ? this.closestMatchName
          : closestMatchName as String?,
      closestMatchWornCount: identical(closestMatchWornCount, _unset)
          ? this.closestMatchWornCount
          : closestMatchWornCount as int?,
      closestMatchAgeYears: identical(closestMatchAgeYears, _unset)
          ? this.closestMatchAgeYears
          : closestMatchAgeYears as int?,
      projectedCostPerWear: identical(projectedCostPerWear, _unset)
          ? this.projectedCostPerWear
          : projectedCostPerWear as int?,
      carriesPerWeek: identical(carriesPerWeek, _unset)
          ? this.carriesPerWeek
          : carriesPerWeek as int?,
      insteadPairingCount: insteadPairingCount ?? this.insteadPairingCount,
      insteadAssets: insteadAssets ?? this.insteadAssets,
      sourceUrl: identical(sourceUrl, _unset)
          ? this.sourceUrl
          : sourceUrl as String?,
      note: identical(note, _unset) ? this.note : note as String?,
    );
  }
}
