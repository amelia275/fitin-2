import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';

/// Wear log contoh untuk pratinjau 09 (PRD: 18 looks · 86 wears).
///
/// Dipakai hanya di test/pratinjau. Aplikasi nyata mulai dari 09a sampai user
/// benar-benar mencatat pemakaian (R-7.6).
const _idleNames = {'Black Blazer', 'Beige Chinos', 'Tan Loafers'};

const _topWears = {
  'Ivory Silk Blouse': 12,
  'Court Sneakers': 9,
  'Rose Wide-Leg': 7,
};

List<WearLog> seedWearLogs(DateTime now, List<ClosetItem> items) {
  final eligible = [
    for (final item in items)
      if (!_idleNames.contains(item.name)) item,
  ];
  if (eligible.isEmpty) return const [];

  // 18 hari berbeda dalam 28 hari terakhir → 18 look.
  final lookOffsets = [
    27,
    25,
    24,
    22,
    21,
    19,
    18,
    16,
    15,
    13,
    12,
    10,
    9,
    7,
    6,
    4,
    3,
    1,
  ];
  final logs = <WearLog>[];
  var lookIndex = 0;

  void addWear(ClosetItem item, int daysAgo, WearOccasion occasion) {
    logs.add(
      WearLog(
        id: 'seed-${item.id}-$daysAgo-${logs.length}',
        itemId: item.id,
        wornAt: DateTime(
          now.year,
          now.month,
          now.day,
          12,
        ).subtract(Duration(days: daysAgo, hours: logs.length % 8)),
        occasion: occasion,
      ),
    );
  }

  final occasions = WearOccasion.values;
  final byName = {for (final item in eligible) item.name: item};

  // 3 item teratas sesuai Figma.
  var entry = 0;
  for (final top in _topWears.entries) {
    final item = byName[top.key] ?? eligible[entry];
    for (var i = 0; i < top.value; i++) {
      addWear(
        item,
        lookOffsets[lookIndex % lookOffsets.length],
        occasions[entry % occasions.length],
      );
      lookIndex++;
    }
    entry++;
  }

  // Sisanya dibagikan merata ke item lain sampai total 86 wears.
  final rest = [
    for (final item in eligible)
      if (!_topWears.containsKey(item.name)) item,
  ];
  var round = 0;
  while (logs.length < 86 && rest.isNotEmpty) {
    for (final item in rest) {
      if (logs.length >= 86) break;
      addWear(
        item,
        lookOffsets[lookIndex % lookOffsets.length],
        occasions[round % occasions.length],
      );
      lookIndex++;
    }
    round++;
  }

  // Bulan lalu: lebih sedikit look & lebih sedikit wears supaya trenCPW turun.
  var previousAdded = 0;
  for (var day = 2; day <= 27 && previousAdded < 98; day += 3) {
    final item = rest[previousAdded % rest.length];
    final wornAt = DateTime(now.year, now.month - 1, day, 10);
    logs.add(
      WearLog(
        id: 'seed-prev-$day-$previousAdded',
        itemId: item.id,
        wornAt: wornAt,
        occasion: occasions[previousAdded % occasions.length],
      ),
    );
    previousAdded++;
  }
  while (previousAdded < 98 && rest.isNotEmpty) {
    final item = rest[previousAdded % rest.length];
    logs.add(
      WearLog(
        id: 'seed-prev-extra-$previousAdded',
        itemId: item.id,
        wornAt: DateTime(now.year, now.month - 1, 28, 10 + previousAdded % 8),
        occasion: occasions[previousAdded % occasions.length],
      ),
    );
    previousAdded++;
  }

  return logs;
}
