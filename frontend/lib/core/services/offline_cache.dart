import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Cache ringan untuk tampilan terakhir saat perangkat offline.
/// Menyimpan JSON model yang sudah ada, bukan whole-screen state.
class OfflineCache {
  const OfflineCache();

  Future<List<Map<String, Object?>>?> readList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('offline.$key');
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return [
        for (final entry in decoded)
          if (entry is Map) Map<String, Object?>.from(entry),
      ];
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, Object?>?> readMap(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('offline.$key');
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return Map<String, Object?>.from(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeList(String key, List<Map<String, Object?>> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('offline.$key', jsonEncode(items));
    } catch (_) {
      // Cache gagal ditulis tidak boleh menggagalkan permintaan API.
    }
  }

  Future<void> writeMap(String key, Map<String, Object?> value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('offline.$key', jsonEncode(value));
    } catch (_) {
      // Cache gagal ditulis tidak boleh menggagalkan permintaan API.
    }
  }
}
