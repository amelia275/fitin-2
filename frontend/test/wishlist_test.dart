import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_store.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_verdict_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

class _EmptyWishlist extends WishlistNotifier {
  @override
  Future<List<WishlistSave>> build() async => const [];
}

Future<ProviderContainer> _container({WishlistRepository? repository}) async {
  final container = ProviderContainer(
    overrides: [
      wishlistRepositoryProvider.overrideWithValue(
        repository ?? MemoryWishlistRepository(seedWishlist()),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(wishlistProvider.future);
  return container;
}

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpWishlist(
  WidgetTester tester, {
  ClosetRepository? closetRepository,
  WishlistRepository? wishlistRepository,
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
          wishlistRepository ?? MemoryWishlistRepository(seedWishlist()),
        ),
        ...overrides,
      ],
      child: const FitInApp(initialLocation: '/wishlist'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('data wishlist', () {
    test('seed berisi 3 save dengan total Rp 2.447.000', () {
      final saves = seedWishlist();

      expect(saves.length, 3);
      expect(
        saves.map((s) => s.price).fold<int>(0, (a, b) => a + (b ?? 0)),
        2447000,
      );
      expect(
        saves.where((s) => s.verdict == WishlistVerdict.worthIt).length,
        1,
      );
      expect(
        saves.where((s) => s.verdict == WishlistVerdict.unchecked).length,
        1,
      );
      expect(saves.where((s) => s.verdict == WishlistVerdict.skip).length, 1);
    });

    test('JSON bolak-balik mempertahankan verdict dan bukti', () {
      final original = seedWishlist().first;
      final copy = WishlistSave.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.verdict, original.verdict);
      expect(copy.price, original.price);
      expect(copy.pairingCount, 6);
      expect(copy.pairingAssets.length, 3);
      expect(copy.closestMatchName, 'Everyday Tote');
      expect(copy.projectedCostPerWear, 6000);
    });

    test('keep dan hapus bertahan setelah dimuat ulang', () async {
      final repository = MemoryWishlistRepository(seedWishlist());
      final container = await _container(repository: repository);

      expect(container.read(wishlistSavesProvider).length, 3);
      expect(repository.saveCount, 0);

      container.read(wishlistProvider.notifier).keepAnyway('wsh-02');
      final kept = container
          .read(wishlistSavesProvider)
          .firstWhere((s) => s.id == 'wsh-02');
      expect(kept.keptAnyway, isTrue);

      final reloaded = await _container(repository: repository);
      expect(
        reloaded
            .read(wishlistSavesProvider)
            .firstWhere((s) => s.id == 'wsh-02')
            .keptAnyway,
        isTrue,
      );

      reloaded.read(wishlistProvider.notifier).remove('wsh-01');
      final again = await _container(repository: repository);
      expect(again.read(wishlistSavesProvider).length, 2);
      expect(
        again.read(wishlistSavesProvider).any((s) => s.id == 'wsh-01'),
        isFalse,
      );
    });
  });

  group('layar 08', () {
    testWidgets('menampilkan 3 save, total, filter, dan catatan 42 item', (
      tester,
    ) async {
      await pumpWishlist(tester);

      expect(find.text('3 saves · Rp 2.447.000 in mind'), findsOneWidget);
      expect(find.text('All 3'), findsOneWidget);
      expect(find.text('Worth it'), findsOneWidget);
      expect(find.text('Unchecked'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      expect(find.text('Tan Leather Tote'), findsOneWidget);
      expect(find.text('Rose Pleated Trousers'), findsOneWidget);
      expect(find.text('Cream Linen Blazer'), findsOneWidget);
      expect(find.text('Pairs with 6 pieces'), findsOneWidget);
      expect(find.text('Not checked yet'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Every save is checked against the 42 pieces you own.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Every save is checked against the 42 pieces you own.'),
        findsOneWidget,
      );
    });

    testWidgets('filter Worth it, Unchecked, dan Skip menyaring kartu', (
      tester,
    ) async {
      await pumpWishlist(tester);

      await tester.tap(find.byKey(const ValueKey('wishlist-filter-worth-it')));
      await tester.pumpAndSettle();
      expect(find.text('Tan Leather Tote'), findsOneWidget);
      expect(find.text('Rose Pleated Trousers'), findsNothing);
      expect(find.text('Cream Linen Blazer'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('wishlist-filter-unchecked')));
      await tester.pumpAndSettle();
      expect(find.text('Cream Linen Blazer'), findsOneWidget);
      expect(find.text('Tan Leather Tote'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('wishlist-filter-skip')));
      await tester.pumpAndSettle();
      expect(find.text('SKIPPED'), findsOneWidget);
      expect(find.text('1 SAVE'), findsOneWidget);
      expect(find.text('WHY IT\'S A SKIP'), findsOneWidget);
      expect(find.text('Same cut you already own.'), findsOneWidget);
      expect(
        find.text('Closest match: Rose Wide-Leg, worn 7×'),
        findsOneWidget,
      );
      expect(find.text('Tan Leather Tote'), findsNothing);
    });

    testWidgets('detail worth it menampilkan pairing, closest match, dan CPW', (
      tester,
    ) async {
      await pumpWishlist(tester);

      await tester.tap(find.text('Tan Leather Tote'));
      await tester.pumpAndSettle();

      expect(find.text('Bags · saved 5 days ago'), findsOneWidget);
      expect(find.text('WHY IT WORKS'), findsOneWidget);
      expect(find.text('Pairs with 6 pieces you own.'), findsOneWidget);
      expect(find.text('+3 more'), findsOneWidget);
      expect(
        find.text('Closest match: Everyday Tote, 3 years old.'),
        findsOneWidget,
      );
      expect(find.text('COST PER WEAR'), findsOneWidget);
      expect(find.text('Rp 6.000'), findsOneWidget);
      expect(find.text('per wear · 4 carries a week'), findsOneWidget);
      expect(find.text('Remove save'), findsOneWidget);
      expect(find.text('I bought it'), findsOneWidget);
    });

    testWidgets('detail skip bisa Keep it anyway lalu menjadi KEPT BY YOU', (
      tester,
    ) async {
      await pumpWishlist(tester);

      await tester.tap(find.text('Rose Pleated Trousers'));
      await tester.pumpAndSettle();

      expect(find.text('WHY IT\'S A SKIP'), findsOneWidget);
      expect(find.text('INSTEAD OF BUYING'), findsOneWidget);
      expect(find.text('3 pairings you own'), findsOneWidget);
      expect(find.text('Try these before you buy.'), findsOneWidget);
      expect(find.text('Keep it anyway'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('wishlist-keep-anyway')));
      await tester.pumpAndSettle();

      expect(find.text('KEPT BY YOU'), findsOneWidget);
      expect(find.text('WHY WE FLAGGED IT'), findsOneWidget);
      expect(find.text('WHAT HAPPENS NOW'), findsOneWidget);
      expect(find.text('It stays in your wishlist.'), findsOneWidget);
      expect(find.text('I bought it'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left).first);
      await tester.pumpAndSettle();

      expect(find.text('KEPT BY YOU'), findsOneWidget);
      expect(find.text('Tan Leather Tote'), findsOneWidget);
    });

    testWidgets('Remove save meminta konfirmasi lalu menghapus dari daftar', (
      tester,
    ) async {
      await pumpWishlist(tester);

      await tester.tap(find.text('Tan Leather Tote'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('wishlist-remove-save')));
      await tester.pumpAndSettle();

      expect(find.text('Remove this save?'), findsOneWidget);
      expect(
        find.text(
          'Tan Leather Tote leaves your wishlist. It won\'t be added to your closet.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('wishlist-remove-confirm')));
      await tester.pumpAndSettle();

      expect(find.text('2 saves · Rp 1.198.000 in mind'), findsOneWidget);
      expect(find.text('Tan Leather Tote'), findsNothing);
      expect(find.text('Save removed'), findsOneWidget);
    });

    testWidgets('wishlist kosong menampilkan 08b dan CTA', (tester) async {
      await pumpWishlist(
        tester,
        overrides: [wishlistProvider.overrideWith(_EmptyWishlist.new)],
      );

      expect(find.text('Nothing saved yet.'), findsOneWidget);
      expect(find.text('Nothing saved yet'), findsOneWidget);
      expect(find.text('Save your first piece'), findsOneWidget);
      expect(find.text('HOW CHECKS WORK'), findsOneWidget);
      expect(find.text('Pairs with pieces you already own'), findsOneWidget);
      expect(find.text('Flags near-duplicates before you buy'), findsOneWidget);
      expect(
        find.text('Projects cost per wear before you commit'),
        findsOneWidget,
      );
      expect(
        find.text('Every save is checked against the 42 pieces you own.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('wishlist-empty-save')));
      await tester.pumpAndSettle();
      expect(find.text('Save something'), findsOneWidget);
    });

    testWidgets('perangkat baru melihat copy wishlist kosong yang ramah', (
      tester,
    ) async {
      await pumpWishlist(
        tester,
        closetRepository: MemoryClosetRepository(const []),
        wishlistRepository: MemoryWishlistRepository(),
      );

      expect(
        find.text(
          "Save a piece you're thinking about. FitIn will check it against your closet as you add pieces.",
        ),
        findsOneWidget,
      );
      expect(
        find.text('Checks get sharper as your closet grows.'),
        findsOneWidget,
      );
    });

    testWidgets('alur save item berhasil hingga disimpan', (tester) async {
      await pumpWishlist(tester);
      await tester.tap(find.byKey(const ValueKey('wishlist-add-save')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('save-link-field')),
        'shop.example.com/black-ribbed-top',
      );
      await tester.enterText(
        find.byKey(const ValueKey('save-name-field')),
        'Black Ribbed Top',
      );
      await tester.tap(find.byKey(const ValueKey('save-check-cta')));
      await tester.pumpAndSettle();

      expect(find.text('Black Ribbed Top'), findsOneWidget);
      expect(find.byType(WishlistVerdictPill), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('save-save-anyway')));
      await tester.pumpAndSettle();

      expect(find.text('Saved to your wishlist'), findsOneWidget);
      expect(find.text('Black Ribbed Top'), findsOneWidget);
    });

    testWidgets('link tidak valid menampilkan error inline tanpa menyimpan', (
      tester,
    ) async {
      await pumpWishlist(tester);
      await tester.tap(find.byKey(const ValueKey('wishlist-add-save')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('save-link-field')),
        'not a url',
      );
      await tester.enterText(
        find.byKey(const ValueKey('save-name-field')),
        'Mystery Item',
      );
      await tester.tap(find.byKey(const ValueKey('save-check-cta')));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid website link (e.g. shop.example.com)'),
        findsOneWidget,
      );
      expect(find.text('Check this save'), findsOneWidget);
      expect(find.text('THE EVIDENCE'), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(FitInApp)),
      );
      expect(container.read(wishlistSavesProvider).length, 3);
    });

    testWidgets('I bought it menampilkan 08d, lalu 08i menyimpan detail', (
      tester,
    ) async {
      await pumpWishlist(tester);

      await tester.tap(find.text('Tan Leather Tote'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wishlist-bought')));
      await tester.pumpAndSettle();

      expect(find.text('Added to your closet'), findsOneWidget);
      expect(find.text('42 → 43 items'), findsOneWidget);
      expect(find.text('3 → 2 saves'), findsOneWidget);
      expect(find.text('starts at Rp 1.249.000'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bought-add-details')));
      await tester.pumpAndSettle();

      expect(find.text('Add details'), findsOneWidget);
      expect(
        find.text('One last step so matches and Insights work.'),
        findsOneWidget,
      );
      expect(find.text('PURCHASE PRICE (OPTIONAL)'), findsOneWidget);
      expect(find.text('Tan Leather Tote'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bought-details-save')));
      await tester.pumpAndSettle();

      expect(find.text('Changes saved'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FitInApp)),
      );
      expect(container.read(closetItemsProvider).length, 43);
      expect(container.read(wishlistSavesProvider).length, 2);
      expect(
        container
            .read(closetItemsProvider)
            .any((item) => item.name == 'Tan Leather Tote'),
        isTrue,
      );
    });
  });
}
