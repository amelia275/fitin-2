import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/insights/domain/insights_calculator.dart';
import 'package:fitin_app/features/insights/domain/insights_summary.dart';

/// Waktu "hari ini" bisa diganti di test/pratinjau supaya angka deterministik.
final insightsNowProvider = Provider<DateTime>((ref) => DateTime.now());

final insightsCalculatorProvider = Provider<InsightsCalculator>(
  (ref) => const InsightsCalculator(),
);

/// 0 = bulan ini, 1 = bulan lalu. Bisa diganti lewat dropdown di 09.
class InsightsPeriodNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void set(int offset) => state = offset;
}

final insightsPeriodOffsetProvider =
    NotifierProvider<InsightsPeriodNotifier, int>(InsightsPeriodNotifier.new);

/// Ringkasan 09. `null` = data closet/wear log masih dimuat.
///
/// PRD R-7.7 meminta agregasi di server; untuk sekarang klien menghitung dari
/// data lokal yang sama dengan Closet (antarmuka bisa diganti repository HTTP).
final insightsProvider = Provider<InsightsSummary?>((ref) {
  if (ref.watch(closetLoadingProvider)) return null;

  final logsAsync = ref.watch(wearLogProvider);
  if (logsAsync.isLoading) return null;

  final today = ref.watch(insightsNowProvider);
  final offset = ref.watch(insightsPeriodOffsetProvider);
  final day = today.day > 28 ? 28 : today.day;
  final now = DateTime(today.year, today.month - offset, day);

  return ref
      .watch(insightsCalculatorProvider)
      .calculate(
        items: ref.watch(closetItemsProvider),
        logs: logsAsync.value ?? const [],
        now: now,
      );
});
