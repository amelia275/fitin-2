import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';
import 'package:fitin_app/features/stylist/domain/stylist_look.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

Map<String, Object?> apiData(Object? payload) {
  if (payload is Map) {
    final data = payload['data'];
    if (data is Map) return Map<String, Object?>.from(data);
    return Map<String, Object?>.from(payload);
  }
  return const <String, Object?>{};
}

List<Map<String, Object?>> apiList(Object? payload, {String key = 'data'}) {
  if (payload is Map) {
    final value = payload[key];
    if (value is List) {
      return [
        for (final item in value)
          if (item is Map) Map<String, Object?>.from(item),
      ];
    }
  }
  if (payload is List) {
    return [
      for (final item in payload)
        if (item is Map) Map<String, Object?>.from(item),
    ];
  }
  return const [];
}

int colorHexFromApi(Object? raw) {
  if (raw is num) return raw.toInt();
  if (raw is String) {
    final hex = raw.replaceFirst('#', '');
    if (hex.length == 6) {
      return int.tryParse('FF$hex', radix: 16) ?? 0xFFEFE6DA;
    }
  }
  return 0xFFEFE6DA;
}

ClosetCategory categoryFromApi(Object? raw) {
  final slug = raw is Map ? raw['slug'] : raw;
  return switch (slug) {
    'bottoms' => ClosetCategory.bottoms,
    'shoes' => ClosetCategory.shoes,
    'bags' => ClosetCategory.bags,
    'outerwear' => ClosetCategory.outerwear,
    _ => ClosetCategory.tops,
  };
}

ItemStatus itemStatusFromApi(Object? raw) => switch (raw) {
  'needs_wash' => ItemStatus.needsWash,
  'in_laundry' => ItemStatus.inLaundry,
  _ => ItemStatus.ready,
};

WishlistVerdict verdictFromApi(Object? raw) => switch (raw) {
  'worth_it' => WishlistVerdict.worthIt,
  'skip' => WishlistVerdict.skip,
  _ => WishlistVerdict.unchecked,
};

DateTime? dateFromApi(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

DateTime? dayFromApi(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw.length == 10 ? '${raw}T00:00:00Z' : raw);
}

ClosetItem closetItemFromApi(Map<String, Object?> json) {
  final category = categoryFromApi(json['category']);
  final photo = json['photo_url'] ?? json['photo_path'];
  final wears = (json['wears_count'] as num?)?.toInt() ?? 0;

  return ClosetItem(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    category: category,
    colorName: (json['color_name'] ?? '').toString(),
    colorHex: colorHexFromApi(json['color_hex']),
    asset: (photo as String?) ?? '',
    status: itemStatusFromApi(json['status']),
    price: (json['price'] as num?)?.toInt(),
    addedAt:
        dateFromApi(json['added_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    wearsCount: wears,
    wearsSinceWash: (json['wears_since_wash'] as num?)?.toInt() ?? 0,
    lastWorn: dayFromApi(json['last_worn_at']),
    brand: json['brand'] as String?,
  );
}

WishlistSave wishlistSaveFromApi(Map<String, Object?> json) {
  final evidence = json['evidence'];
  final evidenceList = evidence is List
      ? evidence.map((value) => value.toString()).toList()
      : const <String>[];

  return WishlistSave(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    category: categoryFromApi(json['category']),
    colorName: (json['color_name'] ?? '').toString(),
    colorHex: colorHexFromApi(json['color_hex']),
    asset: (json['photo_url'] as String?) ?? '',
    price: (json['price'] as num?)?.toInt(),
    savedAt:
        dateFromApi(json['saved_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    verdict: verdictFromApi(json['verdict']),
    keptAnyway: json['kept_anyway'] as bool? ?? false,
    pairingCount: (json['pairing_count'] as num?)?.toInt() ?? 0,
    closestMatchName: evidenceList.isEmpty ? null : evidenceList.first,
    projectedCostPerWear: (json['projected_cpw'] as num?)?.toInt(),
    carriesPerWeek: 4,
    sourceUrl: json['url'] as String?,
  );
}

StylistReasonKind reasonKindForIndex(int index) => switch (index % 3) {
  0 => StylistReasonKind.breathable,
  1 => StylistReasonKind.palette,
  _ => StylistReasonKind.occasion,
};

StylistLook stylistLookFromApi(Map<String, Object?> json) {
  final reasonValues = json['reasons'];
  final reasons = reasonValues is List
      ? reasonValues.map((value) => value.toString()).toList()
      : const <String>[];

  final itemsJson = json['items'];
  final items = <ClosetItem>[];
  if (itemsJson is List) {
    for (final entry in itemsJson) {
      if (entry is! Map) continue;
      final role = (entry['role'] ?? '').toString();
      items.add(
        ClosetItem(
          id: (entry['id'] ?? '').toString(),
          name: (entry['name'] ?? '').toString(),
          category: switch (role) {
            'bottom' => ClosetCategory.bottoms,
            'shoes' => ClosetCategory.shoes,
            'bag' => ClosetCategory.bags,
            _ => ClosetCategory.tops,
          },
          colorName: 'Tan',
          colorHex: 0xFFB98C63,
          asset: (entry['photo_url'] as String?) ?? '',
          status: ItemStatus.ready,
          price: null,
          addedAt: DateTime.fromMillisecondsSinceEpoch(0),
        ),
      );
    }
  }

  return StylistLook(
    index: (json['position'] as num?)?.toInt() ?? 1,
    title: (json['title'] ?? '').toString(),
    context: (json['context'] ?? '').toString(),
    score: (json['match_score'] as num?)?.toInt() ?? 0,
    items: items,
    reasons: [
      for (var i = 0; i < reasons.length; i++)
        StylistReason(
          kind: reasonKindForIndex(i),
          value: reasons[i],
          readyText: reasons[i],
        ),
    ],
    remoteId: (json['id'] as num?)?.toInt(),
  );
}

UserProfile userProfileFromApi(Map<String, Object?> json) {
  ProfileSize size = ProfileSize.m;
  final sizes = json['sizes'];
  final rawSize = sizes is Map ? sizes['top'] : null;
  for (final value in ProfileSize.values) {
    if (value.name == rawSize) size = value;
  }

  return UserProfile(
    name: (json['name'] ?? 'Ayu Prameswari').toString(),
    email: (json['email'] ?? 'ayu.prameswari@gmail.com').toString(),
    joinedAt: dateFromApi(json['member_since']) ?? DateTime(2025, 3, 1),
    notifications: json['notifications_enabled'] as bool? ?? true,
    size: size,
  );
}
