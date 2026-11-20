import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitin_app/features/closet/domain/wear_log.dart';

/// Riwayat pemakaian per item. Disimpan terpisah dari daftar closet supaya
/// log wear bisa dipakai Insights tanpa memuat foto/atribut item.
abstract interface class WearLogRepository {
  Future<List<WearLog>> load();

  Future<void> save(List<WearLog> logs);
}

class LocalWearLogRepository implements WearLogRepository {
  static const _key = 'closet.wear_logs';
  static const _version = 1;

  @override
  Future<List<WearLog>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return const [];
      final list = decoded['items'];
      if (list is! List) return const [];

      return [
        for (final entry in list)
          if (entry is Map<String, Object?>) WearLog.fromJson(entry),
      ];
    } catch (error) {
      debugPrint('Wear log lokal tidak bisa dibaca: $error');
      return const [];
    }
  }

  @override
  Future<void> save(List<WearLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'version': _version,
        'items': [for (final log in logs) log.toJson()],
      }),
    );
  }
}

class MemoryWearLogRepository implements WearLogRepository {
  MemoryWearLogRepository([List<WearLog> initial = const []])
    : _logs = List<WearLog>.of(initial);

  List<WearLog> _logs;
  int saveCount = 0;

  @override
  Future<List<WearLog>> load() async => List<WearLog>.of(_logs);

  @override
  Future<void> save(List<WearLog> logs) async {
    _logs = List<WearLog>.of(logs);
    saveCount++;
  }
}
