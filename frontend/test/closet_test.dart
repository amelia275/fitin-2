import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/data/closet_store.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

class _EmptyCloset extends ClosetNotifier {
  @override
  List<ClosetItem> build() => const [];
}

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpCloset(WidgetTester tester, {List<Override> overrides = const []}) async {
  await _usePhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [heroAutoAdvanceProvider.overrideWithValue(false), ...overrides],
      child: const FitInApp(initialLocation: '/closet'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('data closet', () {
    test('seed menghasilkan 42 item dengan 28/9/5 dan 5 kategori', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final items = container.read(closetProvider);
      final stats = container.read(closetStatsProvider);
      final counts = container.read(closetByCategoryProvider);

      expect(items, hasLength(42));
      expect(stats.total, 42);
      expect(stats.ready, 28);
      expect(stats.needsWash, 9);
      expect(stats.inLaundry, 5);
      expect(stats.isConsistent, isTrue);

      expect(counts[ClosetCategory.tops], 12);
      expect(counts[ClosetCategory.bottoms], 10);
      expect(counts[ClosetCategory.shoes], 8);
      expect(counts[ClosetCategory.bags], 5);
      expect(counts[ClosetCategory.outerwear], 7);
    });

    test('status needs wash konsisten dengan ambang kategori', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      for (final item in container.read(closetProvider)) {
        final threshold = item.category.washThreshold;
        if (item.needsWash) {
          expect(threshold, isNotNull, reason: '${item.name} tidak boleh needs wash');
          expect(item.wearsSinceWash, greaterThanOrEqualTo(threshold!));
        }
        if (item.isReady && threshold != null) {
          expect(item.wearsSinceWash, lessThan(threshold));
        }
      }
    });

    test('cost per wear: 312.000 / 12 = 26.000, harga kosong = null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final blouse = container.read(closetProvider).firstWhere(
        (item) => item.id == 'itm-01',
      );
      expect(blouse.price, 312000);
      expect(blouse.wearsCount, 12);
      expect(blouse.costPerWear, 26000);

      final noPrice = container.read(closetProvider).firstWhere(
        (item) => item.price == null,
      );
      expect(noPrice.costPerWear, isNull);
    });

    test('mark as worn mengubah angka dan Home ikut bergerak', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(homeContentProvider.future);

      final before = container.read(closetStatsProvider);
      expect(before.ready, 28);
      expect(before.needsWash, 9);

      // Tops punya ambang 1, jadi sekali pakai langsung perlu cuci.
      container.read(closetProvider.notifier).markWorn('itm-01');

      final after = container.read(closetStatsProvider);
      expect(after.total, 42);
      expect(after.ready, 27);
      expect(after.needsWash, 10);
      expect(after.inLaundry, 5);
      expect(after.isConsistent, isTrue);

      final homeStats = container.read(homeFeedProvider).value?.stats;
      expect(homeStats?.ready, 27);
      expect(homeStats?.needsWash, 10);
    });

    test('tandai dicuci mengembalikan item ke ready', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(closetProvider.notifier).markWashed('itm-02');

      final item = container.read(closetProvider).firstWhere(
        (i) => i.id == 'itm-02',
      );
      expect(item.status, ItemStatus.ready);
      expect(item.wearsSinceWash, 0);
      expect(container.read(closetStatsProvider).ready, 29);
    });

    test('tambah & hapus item memengaruhi total', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(closetProvider.notifier);
      final now = DateTime(2026, 11, 19);
      notifier.add(
        ClosetItem(
          id: 'test-1',
          name: 'Test Jacket',
          category: ClosetCategory.outerwear,
          colorName: 'Black',
          colorHex: 0xFF000000,
          asset: 'assets/images/item_ivory_blouse.png',
          status: ItemStatus.ready,
          price: 100000,
          addedAt: now,
        ),
      );

      expect(container.read(closetStatsProvider).total, 43);
      expect(container.read(closetProvider).first.id, 'test-1');

      notifier.remove('test-1');
      expect(container.read(closetStatsProvider).total, 42);
    });
  });

  group('layar Closet', () {
    testWidgets('menampilkan grid, angka 42/28/9/5 dari data', (tester) async {
      await pumpCloset(tester);

      expect(find.text('Your wardrobe'), findsOneWidget);
      expect(find.text('Closet Reality'), findsOneWidget);
      expect(find.text('42 ITEMS'), findsOneWidget);
      expect(find.text('All 42'), findsOneWidget);

      final ready = find.byKey(const ValueKey('closet-pill-ready'));
      final wash = find.byKey(const ValueKey('closet-pill-wash'));
      final laundry = find.byKey(const ValueKey('closet-pill-laundry'));
      expect(find.descendant(of: ready, matching: find.text('28')), findsOneWidget);
      expect(find.descendant(of: wash, matching: find.text('9')), findsOneWidget);
      expect(
        find.descendant(of: laundry, matching: find.text('5')),
        findsOneWidget,
      );

      expect(find.text('Ivory Silk Blouse'), findsOneWidget);
    });

    testWidgets('filter Shoes hanya menampilkan sepatu', (tester) async {
      await pumpCloset(tester);

      await tester.tap(find.byKey(const ValueKey('closet-tab-shoes')));
      await tester.pumpAndSettle();

      expect(find.text('8 RESULTS'), findsOneWidget);
      expect(find.text('Court Sneakers'), findsOneWidget);
      expect(find.text('Ivory Silk Blouse'), findsNothing);
    });

    testWidgets('pencarian tanpa hasil menampilkan 02a', (tester) async {
      await pumpCloset(tester);

      await tester.enterText(find.byType(TextField).first, 'sequin');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Nothing matches “sequin”'), findsOneWidget);
      expect(find.text('0 RESULTS'), findsOneWidget);

      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();

      expect(find.text('Ivory Silk Blouse'), findsOneWidget);
    });

    testWidgets('mark as worn lewat sheet mengubah Closet & Home', (tester) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();

      expect(find.text('UPDATE THIS PIECE'), findsOneWidget);
      await tester.tap(find.text('Mark as worn'));
      await tester.pumpAndSettle();

      final ready = find.byKey(const ValueKey('closet-pill-ready'));
      final wash = find.byKey(const ValueKey('closet-pill-wash'));
      expect(find.descendant(of: ready, matching: find.text('27')), findsOneWidget);
      expect(find.descendant(of: wash, matching: find.text('10')), findsOneWidget);

      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();

      expect(find.text('27'), findsWidgets);
      expect(find.text('10'), findsWidgets);
    });

    testWidgets('tambah item langsung menambah total', (tester) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('add-item-name')),
        'Silk Scarf',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save piece'));
      await tester.pumpAndSettle();

      expect(find.text('43 ITEMS'), findsOneWidget);
      expect(find.text('Silk Scarf'), findsOneWidget);
    });

    testWidgets('closet kosong menampilkan 02b, bukan grid', (tester) async {
      await pumpCloset(
        tester,
        overrides: [closetProvider.overrideWith(_EmptyCloset.new)],
      );

      expect(find.text('Your closet is empty'), findsOneWidget);
      expect(find.text('Add your first piece'), findsOneWidget);
      expect(find.text('WHAT HAPPENS NEXT'), findsOneWidget);
      expect(find.text('42 ITEMS'), findsNothing);
    });

    testWidgets('Home ikut kosong saat closet kosong', (tester) async {
      await _usePhone(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            heroAutoAdvanceProvider.overrideWithValue(false),
            closetProvider.overrideWith(_EmptyCloset.new),
          ],
          child: const FitInApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your closet is still empty'), findsOneWidget);
      expect(find.text('Add your first piece'), findsOneWidget);
    });
  });
}
