import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Kontrak penyimpanan wishlist.
///
/// `load()` mengembalikan `null` bila perangkat belum pernah punya data —
/// di situlah seed demo dipakai. List kosong berarti user memang sudah
/// menghapus semua save, jadi demo tidak muncul lagi.
abstract interface class WishlistRepository {
  Future<List<WishlistSave>?> load();

  Future<void> save(List<WishlistSave> saves);
}

/// Penyimpanan lokal di perangkat. Nanti lapisan API bisa memakai antarmuka
/// yang sama, atau repository ini menjadi cache offline (PRD R-2.5).
class LocalWishlistRepository implements WishlistRepository {
  static const _key = 'wishlist.saves';
  static const _version = 1;

  @override
  Future<List<WishlistSave>?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;

      final list = decoded['saves'];
      if (list is! List) return null;

      return [
        for (final entry in list)
          if (entry is Map<String, Object?>) WishlistSave.fromJson(entry),
      ];
    } catch (error) {
      // Data rusak / plugin tidak tersedia: kembali ke seed daripada crash.
      debugPrint('Wishlist lokal tidak bisa dibaca: $error');
      return null;
    }
  }

  @override
  Future<void> save(List<WishlistSave> saves) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'version': _version,
        'saves': [for (final save in saves) save.toJson()],
      }),
    );
  }
}

/// Dipakai widget test & pratinjau: tidak menyentuh disk, tapi tetap
/// menyimpan state di memori sehingga alur simpan→muat ulang bisa diuji.
class MemoryWishlistRepository implements WishlistRepository {
  MemoryWishlistRepository([List<WishlistSave>? initial]) : _saves = initial;

  List<WishlistSave>? _saves;

  /// Jumlah `save()` — dipakai test untuk memastikan seed hanya ditulis sekali.
  int saveCount = 0;

  @override
  Future<List<WishlistSave>?> load() async =>
      _saves == null ? null : List<WishlistSave>.of(_saves!);

  @override
  Future<void> save(List<WishlistSave> saves) async {
    _saves = List<WishlistSave>.of(saves);
    saveCount++;
  }
}
