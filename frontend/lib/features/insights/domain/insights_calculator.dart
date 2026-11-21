import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/insights/domain/insights_summary.dart';

/// Mengubah closet + wear log menjadi angka Insight (PRD §8.5).
///
/// Murni Dart, tanpa Flutter: mudah diuji dan nanti bisa dipindah ke server.
class InsightsCalculator {
  const InsightsCalculator();

  InsightsSummary calculate({
    required List<ClosetItem> items,
    required List<WearLog> logs,
    required DateTime now,
  }) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    final previousMonth = DateTime(now.year, now.month - 1);

    final current = [
      for (final log in logs)
        if (!log.wornAt.isBefore(monthStart) && log.wornAt.isBefore(nextMonth))
          log,
    ];
    final previous = [
      for (final log in logs)
        if (!log.wornAt.isBefore(previousMonth) &&
            log.wornAt.isBefore(monthStart))
          log,
    ];

    final looks = _distinctDays(current);
    final previousLooks = _distinctDays(previous);
    final weekly = _weeklyLooks(current, now);

    final priceById = {for (final item in items) item.id: item.price ?? 0};
    final distinctItems = {for (final log in current) log.itemId};

    final mostWorn = _mostWorn(items, logs, now: now);
    final idle = _idle(items, logs, now: now);

    return InsightsSummary(
      looksWorn: looks.length,
      looksPrevious: previousLooks.length,
      weeklyLooks: weekly,
      wearsLogged: current.length,
      wearsPrevious: previous.length,
      avgCostPerWear: _averageCost(current, priceById),
      avgCostPrevious: _averageCost(previous, priceById),
      distinctItemsWorn: distinctItems.length,
      totalItems: items.length,
      mostWorn: mostWorn,
      idleItems: idle,
    );
  }

  Set<String> _distinctDays(List<WearLog> logs) => {
    for (final log in logs)
      '${log.wornAt.year}-${log.wornAt.month}-${log.wornAt.day}',
  };

  /// Empat bucket tujuh hari terakhir, dari tertua ke terbaru.
  List<int> _weeklyLooks(List<WearLog> logs, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 27));
    final buckets = List<Set<String>>.generate(4, (_) => <String>{});

    for (final log in logs) {
      final day = DateTime(log.wornAt.year, log.wornAt.month, log.wornAt.day);
      final offset = day.difference(start).inDays;
      if (offset < 0 || offset > 27) continue;
      buckets[offset ~/ 7].add(
        '${log.wornAt.year}-${log.wornAt.month}-${log.wornAt.day}',
      );
    }
    return [for (final bucket in buckets) bucket.length];
  }

  int _averageCost(List<WearLog> logs, Map<String, int> priceById) {
    if (logs.isEmpty) return 0;
    var total = 0;
    for (final log in logs) {
      total += priceById[log.itemId] ?? 0;
    }
    return total ~/ logs.length;
  }

  List<InsightItem> _mostWorn(
    List<ClosetItem> items,
    List<WearLog> logs, {
    required DateTime now,
  }) {
    final since = now.subtract(const Duration(days: 30));
    final counts = <String, int>{};
    for (final log in logs) {
      if (log.wornAt.isBefore(since)) continue;
      counts[log.itemId] = (counts[log.itemId] ?? 0) + 1;
    }

    final byId = {for (final item in items) item.id: item};
    final ranked = [
      for (final entry in counts.entries)
        if (byId.containsKey(entry.key))
          InsightItem(item: byId[entry.key]!, wears: entry.value),
    ]..sort((a, b) => b.wears.compareTo(a.wears));

    return ranked.take(3).toList();
  }

  List<ClosetItem> _idle(
    List<ClosetItem> items,
    List<WearLog> logs, {
    required DateTime now,
  }) {
    final cutoff = now.subtract(const Duration(days: 60));

    /// `last_worn_at` dihitung dari wear log, bukan field statis di seed.
    final latest = <String, DateTime>{};
    for (final log in logs) {
      final current = latest[log.itemId];
      if (current == null || log.wornAt.isAfter(current)) {
        latest[log.itemId] = log.wornAt;
      }
    }

    return [
      for (final item in items)
        if (item.addedAt.isBefore(cutoff))
          if (!latest.containsKey(item.id) || latest[item.id]!.isBefore(cutoff))
            item,
    ]..sort((a, b) => a.name.compareTo(b.name));
  }
}
