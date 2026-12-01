import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/insights/application/insights_providers.dart';
import 'package:fitin_app/features/insights/data/insights_seed.dart';
import 'package:fitin_app/features/insights/domain/insights_calculator.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

final _now = DateTime(2026, 11, 28);

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpInsights(
  WidgetTester tester, {
  required List<WearLog> logs,
}) async {
  await _usePhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heroAutoAdvanceProvider.overrideWithValue(false),
        closetRepositoryProvider.overrideWithValue(
          MemoryClosetRepository(seedCloset(now: _now)),
        ),
        wishlistRepositoryProvider.overrideWithValue(
          MemoryWishlistRepository(seedWishlist()),
        ),
        wearLogRepositoryProvider.overrideWithValue(
          MemoryWearLogRepository(logs),
        ),
        insightsNowProvider.overrideWithValue(_now),
      ],
      child: const FitInApp(initialLocation: '/insights'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('data insight', () {
    test('kalkulator menghasilkan 18 look, 86 wears, dan 3 item idle', () {
      final items = seedCloset(now: _now);
      final logs = seedWearLogs(_now, items);
      final summary = const InsightsCalculator().calculate(
        items: items,
        logs: logs,
        now: _now,
      );

      expect(summary.looksWorn, 18);
      expect(summary.wearsLogged, 86);
      expect(summary.looksPrevious, greaterThan(0));
      expect(summary.wearsPrevious, 98);
      expect(summary.weeklyLooks.length, 4);
      expect(summary.weeklyLooks.reduce((a, b) => a + b), 18);
      expect(summary.mostWorn.length, 3);
      expect(summary.mostWorn.first.item.name, 'Ivory Silk Blouse');
      expect(summary.mostWorn.first.wears, 12);
      expect(summary.idleItems.length, 3);
      expect(summary.idleItems.map((item) => item.name).toList(), [
        'Beige Chinos',
        'Black Blazer',
        'Tan Loafers',
      ]);
      expect(
        summary.utilizationPercent,
        (summary.distinctItemsWorn * 100 / 42).round(),
      );
    });

    test('kalkulator mengembalikan 0 & empty saat belum ada log', () {
      final items = seedCloset(now: _now);
      final summary = const InsightsCalculator().calculate(
        items: items,
        logs: const [],
        now: _now,
      );

      expect(summary.isEmpty, isTrue);
      expect(summary.looksWorn, 0);
      expect(summary.wearsLogged, 0);
      expect(summary.mostWorn, isEmpty);
      expect(summary.utilizationPercent, 0);
    });
  });

  group('layar 09', () {
    testWidgets('menampilkan ringkasan, tren, most worn, dan idle', (
      tester,
    ) async {
      final items = seedCloset(now: _now);
      await pumpInsights(tester, logs: seedWearLogs(_now, items));

      expect(find.text('Wear Insights'), findsOneWidget);
      expect(find.text('This month'), findsOneWidget);
      expect(
        find.text('A closer look at how you use your wardrobe.'),
        findsOneWidget,
      );

      expect(find.text('THIS MONTH'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('looks worn'), findsOneWidget);
      expect(find.textContaining('vs Oct'), findsOneWidget);
      expect(find.text('W1'), findsOneWidget);
      expect(find.text('W4'), findsOneWidget);
      expect(find.textContaining('You wore'), findsOneWidget);
      expect(find.textContaining('86 wears logged'), findsOneWidget);

      expect(find.text('MOST WORN'), findsOneWidget);
      expect(find.text('LAST 30 DAYS'), findsOneWidget);
      expect(find.text('Ivory Silk Blouse'), findsOneWidget);
      expect(find.text('12 wears'), findsOneWidget);
      expect(find.text('Court Sneakers'), findsOneWidget);
      expect(find.text('Rose Wide-Leg'), findsOneWidget);

      expect(find.text('TAKE ANOTHER LOOK'), findsOneWidget);
      expect(find.text('3 pieces idle for 60 days'), findsOneWidget);
      expect(find.text('Restyle them'), findsOneWidget);
    });

    testWidgets('dropdown periode bisa mengganti ke bulan lalu', (
      tester,
    ) async {
      final items = seedCloset(now: _now);
      await pumpInsights(tester, logs: seedWearLogs(_now, items));

      expect(find.text('This month'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('insights-period')));
      await tester.pumpAndSettle();

      expect(find.text('Last month'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('insights-period-1')));
      await tester.pumpAndSettle();

      expect(find.text('Last month'), findsOneWidget);
      expect(find.text('LAST MONTH'), findsOneWidget);
    });

    testWidgets('belum ada log menampilkan 09a', (tester) async {
      await pumpInsights(tester, logs: const []);

      expect(find.text('NO DATA YET'), findsOneWidget);
      expect(find.text('Nothing logged yet this month.'), findsOneWidget);
      expect(find.text('Weekly trend appears here'), findsOneWidget);
      expect(find.text('START HERE'), findsOneWidget);
      expect(find.text('Nothing logged yet'), findsOneWidget);
      expect(find.text('Open my closet  →'), findsOneWidget);
      expect(find.text("WHAT YOU'LL SEE"), findsOneWidget);
      expect(find.text('Cost per wear'), findsOneWidget);
      expect(find.text('Most worn'), findsOneWidget);
      expect(find.text('Idle pieces'), findsOneWidget);
    });

    testWidgets('CTA 09a membuka Closet', (tester) async {
      await pumpInsights(tester, logs: const []);

      await tester.tap(find.byKey(const ValueKey('insights-open-closet')));
      await tester.pumpAndSettle();

      expect(find.text('Your wardrobe'), findsOneWidget);
    });
  });
}
