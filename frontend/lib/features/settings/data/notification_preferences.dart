import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi notifikasi & flag pratinjau offline (PRD R-1.4).
class NotificationPreferences {
  const NotificationPreferences({
    this.outfit = true,
    this.laundry = true,
    this.weekly = false,
    this.offlinePreview = false,
  });

  final bool outfit;
  final bool laundry;
  final bool weekly;
  final bool offlinePreview;

  Map<String, Object?> toJson() => {
    'outfit': outfit,
    'laundry': laundry,
    'weekly': weekly,
    'offlinePreview': offlinePreview,
  };

  factory NotificationPreferences.fromJson(Map<String, Object?> json) =>
      NotificationPreferences(
        outfit: json['outfit'] as bool? ?? true,
        laundry: json['laundry'] as bool? ?? true,
        weekly: json['weekly'] as bool? ?? false,
        offlinePreview: json['offlinePreview'] as bool? ?? false,
      );

  NotificationPreferences copyWith({
    bool? outfit,
    bool? laundry,
    bool? weekly,
    bool? offlinePreview,
  }) => NotificationPreferences(
    outfit: outfit ?? this.outfit,
    laundry: laundry ?? this.laundry,
    weekly: weekly ?? this.weekly,
    offlinePreview: offlinePreview ?? this.offlinePreview,
  );
}

abstract interface class NotificationPreferencesRepository {
  Future<NotificationPreferences?> load();
  Future<void> save(NotificationPreferences preferences);
}

class LocalNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  static const _key = 'settings.notifications';

  @override
  Future<NotificationPreferences?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return NotificationPreferences.fromJson(decoded);
    } catch (error) {
      debugPrint('Preferensi tidak bisa dibaca: $error');
      return null;
    }
  }

  @override
  Future<void> save(NotificationPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(preferences.toJson()));
  }
}

class MemoryNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  MemoryNotificationPreferencesRepository([this._preferences]);

  NotificationPreferences? _preferences;

  @override
  Future<NotificationPreferences?> load() async => _preferences;

  @override
  Future<void> save(NotificationPreferences preferences) async =>
      _preferences = preferences;
}
