/// Satu catatan pemakaian (PRD §8.1, R-4.2–R-4.6).
///
/// `id` adalah `client_event_id`: dibuat di perangkat supaya retry jaringan
/// tidak menggandakan wear (R-4.6).
library;

import 'dart:math' as math;

enum WearOccasion { campus, work, dinner, weekend }

enum WearFeel { justRight, aBitWarm, tooMuch }

class WearLog {
  const WearLog({
    required this.id,
    required this.itemId,
    required this.wornAt,
    this.occasion = WearOccasion.campus,
    this.feel,
    this.companionItemIds = const [],
    this.note,
  });

  final String id;
  final String itemId;
  final DateTime wornAt;
  final WearOccasion occasion;
  final WearFeel? feel;
  final List<String> companionItemIds;
  final String? note;

  static final _random = math.Random.secure();

  /// Id unik per perangkat, cukup untuk idempotensi sebelum ada server.
  static String newId() {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    // `1 << 32` menjadi 0 saat dikompilasi ke JavaScript (bitwise 32-bit),
    // jadi pakai literal untuk tetap valid di web.
    final noise = _random.nextInt(0xFFFFFFFF).toRadixString(36);
    return '$stamp-$noise';
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'itemId': itemId,
    'wornAt': wornAt.toIso8601String(),
    'occasion': occasion.name,
    'feel': feel?.name,
    'companionItemIds': companionItemIds,
    'note': note,
  };

  factory WearLog.fromJson(Map<String, Object?> json) {
    return WearLog(
      id: json['id'] as String? ?? '',
      itemId: json['itemId'] as String? ?? '',
      wornAt:
          DateTime.tryParse(json['wornAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      occasion: _byName(
        WearOccasion.values,
        json['occasion'],
        WearOccasion.campus,
      ),
      feel: _nullableByName(WearFeel.values, json['feel']),
      companionItemIds: [
        for (final id in (json['companionItemIds'] as List? ?? const []))
          if (id is String) id,
      ],
      note: json['note'] as String?,
    );
  }

  static T _byName<T extends Enum>(List<T> values, Object? raw, T fallback) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  static T? _nullableByName<T extends Enum>(List<T> values, Object? raw) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
