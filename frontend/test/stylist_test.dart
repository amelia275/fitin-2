import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/core/network/api_mappers.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/data/closet_store.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/stylist/application/stylist_providers.dart';
import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';
import 'package:fitin_app/features/stylist/domain/stylist_engine.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

class _TwoReadyCloset extends ClosetNotifier {
  @override
  Future<List<ClosetItem>> build() async => seedCloset().take(2).toList();
}

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpStylist(
  WidgetTester tester, {
  String location = '/stylist',
  Object? extra,
  ClosetRepository? closetRepository,
  WearLogRepository? wearLogRepository,
  List<Override> overrides = const [],
}) async {
  await _usePhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heroAutoAdvanceProvider.overrideWithValue(false),
        closetRepositoryProvider.overrideWithValue(
          closetRepository ?? MemoryClosetRepository(seedCloset()),
        ),
        wishlistRepositoryProvider.overrideWithValue(
          MemoryWishlistRepository(seedWishlist()),
        ),
        wearLogRepositoryProvider.overrideWithValue(
          wearLogRepository ?? MemoryWearLogRepository(),
        ),
        stylistWeatherProvider.overrideWithValue('28°C humid'),
        stylistWeatherBadgeProvider.overrideWithValue('28°C · Humid'),
        ...overrides,
      ],
      child: FitInApp(initialLocation: location, extra: extra),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('engine stylist', () {
    test('alasan dari server dipakai apa adanya tanpa dirakit ulang', () {
      final look = stylistLookFromApi({
        'id': 1,
        'position': 1,
        'title': 'Look',
        'context': 'Campus',
        'match_score': 96,
        'reasons': ['Breathable cotton for a humid 28°C'],
        'items': [],
      });

      expect(
        look.reasons.single.readyText,
        'Breathable cotton for a humid 28°C',
      );
    });

    test('menghasilkan 4 look dari item ready dengan skor wajar', () {
      final items = seedCloset();
      final looks = const StylistEngine().compose(
        items: items,
        brief: const StylistBrief(place: 'Campus', time: '8am–3pm'),
        weather: '28°C humid',
        now: DateTime(2026, 11, 28),
      );

      expect(looks.length, 4);
      expect(looks.map((look) => look.index).toList(), [1, 2, 3, 4]);
      for (final look in looks) {
        expect(look.score, greaterThanOrEqualTo(0));
        expect(look.score, lessThanOrEqualTo(100));
        expect(look.items, isNotEmpty);
        expect(look.reasons.length, 3);
      }
      expect(looks.first.title, contains('tonal beige'));
    });

    test('tidak menghasilkan look bila closet kosong', () {
      final looks = const StylistEngine().compose(
        items: const [],
        brief: const StylistBrief(place: 'Campus', time: '8am–3pm'),
        weather: '28°C humid',
        now: DateTime(2026, 11, 28),
      );
      expect(looks, isEmpty);
    });
  });

  group('layar 06 / 06a / 07', () {
    testWidgets('06 menampilkan brief, mood, dan angka ready dinamis', (
      tester,
    ) async {
      await pumpStylist(tester);

      expect(find.text('AI STYLIST'), findsOneWidget);
      expect(find.text('What are we dressing for?'), findsOneWidget);
      expect(
        find.text("Tell me the plan. I'll style it from 28 ready pieces."),
        findsOneWidget,
      );
      expect(find.text('QUICK BRIEFS'), findsOneWidget);
      expect(find.text('Morning class'), findsOneWidget);
      expect(find.text('Internship'), findsOneWidget);
      expect(find.text('Dinner out'), findsOneWidget);
      expect(find.text('Formal event'), findsOneWidget);
      expect(find.text('STYLE MOOD · OPTIONAL'), findsOneWidget);
      expect(find.text('Minimal'), findsOneWidget);
      expect(find.text('Romantic'), findsOneWidget);
    });

    testWidgets('06 → 06a → 07 → 07a mencatat look', (tester) async {
      final wearLogs = MemoryWearLogRepository();
      await pumpStylist(tester, wearLogRepository: wearLogs);

      await tester.ensureVisible(find.byKey(const ValueKey('stylist-start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('stylist-start')));
      await tester.pump();

      expect(find.text('Building your look'), findsOneWidget);
      expect(find.text('Reading your closet'), findsOneWidget);
      expect(find.text('YOUR BRIEF'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pumpAndSettle();

      expect(find.text('LOOK 01 OF 4'), findsOneWidget);
      expect(find.text('% MATCH'), findsNothing);
      expect(find.textContaining('% MATCH'), findsOneWidget);
      expect(find.text('WHY THIS WORKS'), findsOneWidget);
      expect(find.text('OTHER OPTIONS'), findsOneWidget);
      expect(find.text('Not this one'), findsOneWidget);
      expect(find.text('Wear this today'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('stylist-not-this-one')));
      await tester.pumpAndSettle();
      expect(find.text('LOOK 02 OF 4'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('stylist-wear-today')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Look logged · 4 pieces'), findsOneWidget);
      expect(find.text('Worn today'), findsOneWidget);

      expect(wearLogs.saveCount, greaterThan(0));
      expect((await wearLogs.load()).length, 4);
    });

    testWidgets('lemari kosong menampilkan ajakan tambah item', (tester) async {
      await pumpStylist(
        tester,
        closetRepository: MemoryClosetRepository(const []),
      );

      expect(find.text('Your closet is empty'), findsOneWidget);
      expect(find.textContaining('Wash '), findsNothing);
      expect(
        find.byKey(const ValueKey('stylist-empty-closet')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('stylist-empty-closet')));
      await tester.pumpAndSettle();
      expect(find.text('Your closet is empty'), findsNothing);
    });

    testWidgets('ready < 3 menampilkan state khusus', (tester) async {
      await pumpStylist(
        tester,
        overrides: [closetProvider.overrideWith(_TwoReadyCloset.new)],
      );

      expect(find.textContaining('Wash '), findsOneWidget);
      expect(find.text('QUICK BRIEFS'), findsNothing);
      expect(
        find.byKey(const ValueKey('stylist-not-enough-closet')),
        findsOneWidget,
      );
    });
  });
}
