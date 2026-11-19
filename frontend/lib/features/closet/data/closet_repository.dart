import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Kontrak penyimpanan isi closet.
///
/// `load()` mengembalikan `null` bila perangkat **belum pernah** punya data
/// (pemasangan baru) — di situlah seed demo dipakai. List kosong berarti user
/// memang sudah menghapus semua item, jadi demo tidak boleh muncul lagi.
abstract interface class ClosetRepository {
  Future<List<ClosetItem>?> load();

  Future<void> save(List<ClosetItem> items);
}

/// Penyimpanan lokal di perangkat. Cukup untuk 42+ item karena isinya JSON
/// kecil; foto tetap berupa file terpisah (path-nya yang disimpan).
///
/// Nanti lapisan API bisa mengimplementasikan antarmuka yang sama, atau
/// repository ini menjadi cache offline (PRD R-2.5).
class LocalClosetRepository implements ClosetRepository {
  static const _key = 'closet.items';
  static const _version = 1;

  @override
  Future<List<ClosetItem>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;

      final list = decoded['items'];
      if (list is! List) return null;

      return [
        for (final entry in list)
          if (entry is Map<String, Object?>) ClosetItem.fromJson(entry),
      ];
    } catch (error) {
      // Data rusak/tidak dikenal: kembali ke seed daripada crash.
      debugPrint('Closet lokal tidak bisa dibaca: $error');
      return null;
    }
  }

  @override
  Future<void> save(List<ClosetItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'version': _version,
        'items': [for (final item in items) item.toJson()],
      }),
    );
  }
}

/// Dipakai widget test & pratinjau: tidak menyentuh disk, tapi tetap
/// menyimpan state di memori sehingga alur simpan→muat ulang bisa diuji.
class MemoryClosetRepository implements ClosetRepository {
  MemoryClosetRepository([List<ClosetItem>? initial]) : _items = initial;

  List<ClosetItem>? _items;

  /// Jumlah `save()` — dipakai test untuk memastikan seed hanya ditulis sekali.
  int saveCount = 0;

  @override
  Future<List<ClosetItem>?> load() async =>
      _items == null ? null : List<ClosetItem>.of(_items!);

  @override
  Future<void> save(List<ClosetItem> items) async {
    _items = List<ClosetItem>.of(items);
    saveCount++;
  }
}
