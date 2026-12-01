import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/core/services/colour_detector.dart';
import 'package:fitin_app/core/services/photo_cropper.dart';
import 'package:fitin_app/core/services/photo_picker.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/data/closet_store.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'connectivity_mock.dart';

class _EmptyCloset extends ClosetNotifier {
  @override
  Future<List<ClosetItem>> build() async => const [];
}

/// Kamera palsu: selalu mengembalikan foto produk yang dibundel.
class _FakePhotoPicker implements PhotoPicker {
  @override
  Future<String?> pick(PhotoSource source) async =>
      'assets/images/item_ivory_blouse.png';
}

/// Crop palsu: tidak memproses gambar sungguhan di widget test.
class _FakePhotoCropper implements PhotoCropper {
  @override
  Future<String> crop({
    required String source,
    required Rect crop,
    required double areaAspect,
  }) async => source;
}

/// Deteksi warna palsu supaya tidak mendekode gambar di widget test.
class _FakeColourDetector implements ColourDetector {
  @override
  Future<DetectedColour?> detect(String source) async =>
      const DetectedColour(name: 'Ivory', colour: Color(0xFFEFE6DA));
}

/// Container dengan penyimpanan di memori, sudah selesai memuat data.
Future<ProviderContainer> _container({ClosetRepository? repository}) async {
  final container = ProviderContainer(
    overrides: [
      closetRepositoryProvider.overrideWithValue(
        repository ?? MemoryClosetRepository(seedCloset()),
      ),
      wishlistRepositoryProvider.overrideWithValue(
        MemoryWishlistRepository(seedWishlist()),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(closetProvider.future);
  await container.read(wishlistProvider.future);
  return container;
}

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpCloset(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await _usePhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heroAutoAdvanceProvider.overrideWithValue(false),
        closetRepositoryProvider.overrideWithValue(
          MemoryClosetRepository(seedCloset()),
        ),
        wishlistRepositoryProvider.overrideWithValue(
          MemoryWishlistRepository(seedWishlist()),
        ),
        wearLogRepositoryProvider.overrideWithValue(MemoryWearLogRepository()),
        photoPickerProvider.overrideWithValue(_FakePhotoPicker()),
        photoCropperProvider.overrideWithValue(_FakePhotoCropper()),
        colourDetectorProvider.overrideWithValue(_FakeColourDetector()),
        ...overrides,
      ],
      child: const FitInApp(initialLocation: '/closet'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('data closet', () {
    test('seed menghasilkan 42 item dengan 28/9/5 dan 5 kategori', () async {
      final container = await _container();

      final items = container.read(closetItemsProvider);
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

    test('status needs wash konsisten dengan ambang kategori', () async {
      final container = await _container();

      for (final item in container.read(closetItemsProvider)) {
        final threshold = item.category.washThreshold;
        if (item.needsWash) {
          expect(
            threshold,
            isNotNull,
            reason: '${item.name} tidak boleh needs wash',
          );
          expect(item.wearsSinceWash, greaterThanOrEqualTo(threshold!));
        }
        if (item.isReady && threshold != null) {
          expect(item.wearsSinceWash, lessThan(threshold));
        }
      }
    });

    test('cost per wear: 312.000 / 12 = 26.000, harga kosong = null', () async {
      final container = await _container();

      final blouse = container
          .read(closetItemsProvider)
          .firstWhere((item) => item.id == 'itm-01');
      expect(blouse.price, 312000);
      expect(blouse.wearsCount, 12);
      expect(blouse.costPerWear, 26000);

      final noPrice = container
          .read(closetItemsProvider)
          .firstWhere((item) => item.price == null);
      expect(noPrice.costPerWear, isNull);
    });

    test('mark as worn mengubah angka dan Home ikut bergerak', () async {
      final container = await _container();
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

    test('tandai dicuci mengembalikan item ke ready', () async {
      final container = await _container();

      container.read(closetProvider.notifier).markWashed('itm-02');

      final item = container
          .read(closetItemsProvider)
          .firstWhere((i) => i.id == 'itm-02');
      expect(item.status, ItemStatus.ready);
      expect(item.wearsSinceWash, 0);
      expect(container.read(closetStatsProvider).ready, 29);
    });

    test('tambah & hapus item memengaruhi total', () async {
      final container = await _container();

      final notifier = container.read(closetProvider.notifier);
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
          addedAt: DateTime(2026, 11, 19),
        ),
      );

      expect(container.read(closetStatsProvider).total, 43);
      expect(container.read(closetItemsProvider).first.id, 'test-1');

      notifier.remove('test-1');
      expect(container.read(closetStatsProvider).total, 42);
    });
  });

  group('penyimpanan lokal', () {
    test('item user bertahan setelah app dibuka lagi', () async {
      final repository = MemoryClosetRepository(seedCloset());

      final first = await _container(repository: repository);
      expect(first.read(closetItemsProvider), hasLength(42));
      expect(repository.saveCount, 0, reason: 'tidak ada seed yang ditulis');

      first.read(closetProvider.notifier).remove('itm-01');
      await Future<void>.delayed(Duration.zero);

      // Simulasi app ditutup lalu dibuka lagi.
      final second = await _container(repository: repository);
      final items = second.read(closetItemsProvider);
      expect(items, hasLength(41));
      expect(items.any((item) => item.id == 'itm-01'), isFalse);
      expect(second.read(closetStatsProvider).total, 41);
      expect(repository.saveCount, 1);
    });

    test('item baru dari kamera bertahan setelah dimuat ulang', () async {
      final repository = MemoryClosetRepository(seedCloset());
      final first = await _container(repository: repository);

      final photo = 'C:/photos/lemari/silk-scarf.jpg';
      first
          .read(closetProvider.notifier)
          .add(
            ClosetItem(
              id: 'cam-1',
              name: 'Silk Scarf',
              category: ClosetCategory.tops,
              colorName: 'Ivory',
              colorHex: 0xFFEFE6DA,
              asset: photo,
              status: ItemStatus.ready,
              price: 150000,
              addedAt: DateTime(2026, 11, 19),
            ),
          );
      await Future<void>.delayed(Duration.zero);

      final second = await _container(repository: repository);
      final item = second.read(closetItemsProvider).first;

      expect(item.id, 'cam-1');
      expect(item.name, 'Silk Scarf');
      expect(item.asset, photo);
      expect(item.photoIsFile, isTrue);
      expect(second.read(closetStatsProvider).total, 43);
    });

    test('closet yang dikosongkan tidak diisi ulang dengan seed', () async {
      final repository = MemoryClosetRepository(const []);

      final container = await _container(repository: repository);

      expect(container.read(closetItemsProvider), isEmpty);
      expect(container.read(closetStatsProvider).total, 0);
      expect(repository.saveCount, 0);
    });

    test('perangkat baru mulai kosong tanpa menulis data contoh', () async {
      final repository = MemoryClosetRepository();

      final container = await _container(repository: repository);

      expect(container.read(closetItemsProvider), isEmpty);
      expect(container.read(closetStatsProvider).total, 0);
      expect(repository.saveCount, 0);
    });

    test('JSON item bolak-balik mempertahankan status dan tanggal', () async {
      final container = await _container();
      final original = container
          .read(closetItemsProvider)
          .firstWhere((item) => item.id == 'itm-02');

      final restored = ClosetItem.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.category, original.category);
      expect(restored.status, original.status);
      expect(restored.price, original.price);
      expect(restored.wearsSinceWash, original.wearsSinceWash);
      expect(restored.lastWorn, original.lastWorn);
      expect(restored.tint, original.tint);
      expect(restored.addedAt, original.addedAt);
    });

    group('LocalClosetRepository', () {
      setUp(() => SharedPreferences.setMockInitialValues({}));

      test('pemasangan baru belum punya data', () async {
        expect(await LocalClosetRepository().load(), isNull);
      });

      test(
        'menyimpan lalu memuat kembali dari penyimpanan perangkat',
        () async {
          final repository = LocalClosetRepository();
          await repository.save([
            ClosetItem(
              id: 'cam-1',
              name: 'Silk Scarf',
              category: ClosetCategory.tops,
              colorName: 'Ivory',
              colorHex: 0xFFEFE6DA,
              asset: 'C:/photos/silk-scarf.jpg',
              status: ItemStatus.needsWash,
              price: 150000,
              addedAt: DateTime(2026, 11, 19),
              wearsCount: 2,
              wearsSinceWash: 1,
              lastWorn: DateTime(2026, 11, 18),
            ),
          ]);

          final loaded = await repository.load();

          expect(loaded, hasLength(1));
          expect(loaded!.single.name, 'Silk Scarf');
          expect(loaded.single.status, ItemStatus.needsWash);
          expect(loaded.single.photoIsFile, isTrue);
          expect(loaded.single.costPerWear, 75000);
        },
      );

      test('data rusak kembali ke seed, bukan crash', () async {
        SharedPreferences.setMockInitialValues({'closet.items': '{bukan json'});
        expect(await LocalClosetRepository().load(), isNull);
      });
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
      expect(
        find.descendant(of: ready, matching: find.text('28')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: wash, matching: find.text('9')),
        findsOneWidget,
      );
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

    testWidgets('detail item menampilkan ringkasan dan spesifikasi', (
      tester,
    ) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();

      expect(find.text('Ivory Silk Blouse'), findsOneWidget);
      expect(find.textContaining('Everyday essential'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('Rp 312.000'), findsOneWidget);
      expect(find.text('Rp 26.000'), findsOneWidget);
      expect(find.text('ITEM DETAILS'), findsOneWidget);
      expect(find.text('Tops'), findsOneWidget);
      expect(find.text('Ivory'), findsOneWidget);
      expect(find.text('Ready to wear'), findsOneWidget);
      expect(find.byKey(const ValueKey('item-edit')), findsOneWidget);
      expect(find.byKey(const ValueKey('item-log-wear')), findsOneWidget);
    });

    testWidgets('log wear menambah wears, toast, dan status Closet', (
      tester,
    ) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('item-log-wear')));
      await tester.pumpAndSettle();

      expect(find.text('Log a wear'), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.textContaining('12 wears'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('wear-submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wear-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Wear logged · 13 total'), findsOneWidget);
      expect(find.text('Logged today'), findsOneWidget);
      expect(find.text('● NEEDS WASHING'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left).first);
      await tester.pumpAndSettle();

      final ready = find.byKey(const ValueKey('closet-pill-ready'));
      final wash = find.byKey(const ValueKey('closet-pill-wash'));
      expect(
        find.descendant(of: ready, matching: find.text('27')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: wash, matching: find.text('10')),
        findsOneWidget,
      );
    });

    testWidgets('worn with picker menambah companion ke log', (tester) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('item-log-wear')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('wear-add-piece')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wear-add-piece')));
      await tester.pumpAndSettle();

      expect(find.text('Worn with'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('picker-itm-02')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-done')));
      await tester.pumpAndSettle();

      expect(find.text('WORN WITH · 1 PIECE'), findsOneWidget);
    });

    testWidgets('edit item menyimpan nama, merek, dan availability', (
      tester,
    ) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('item-edit')));
      await tester.pumpAndSettle();

      expect(find.text('Edit item'), findsWidgets);
      await tester.enterText(
        find.byKey(const ValueKey('edit-item-name')),
        'Ivory Silk Blouse 2',
      );
      await tester.enterText(
        find.byKey(const ValueKey('edit-item-brand')),
        'Atelier',
      );
      await tester.tap(find.byKey(const ValueKey('edit-status-needsWash')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('edit-item-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-item-save')));
      await tester.pumpAndSettle();

      expect(find.text('Ivory Silk Blouse 2'), findsOneWidget);
      expect(find.text('Atelier'), findsOneWidget);
      expect(find.text('Needs washing'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left).first);
      await tester.pumpAndSettle();
      expect(find.text('Ivory Silk Blouse 2'), findsOneWidget);
    });

    testWidgets('hapus item meminta konfirmasi lalu menghapus dari Closet', (
      tester,
    ) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Ivory Silk Blouse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DELETE'));
      await tester.pumpAndSettle();

      expect(find.text('Remove from closet?'), findsOneWidget);
      expect(find.textContaining('leaves your closet'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('delete-confirm')));
      await tester.pumpAndSettle();

      expect(find.text('41 ITEMS'), findsOneWidget);
      expect(find.text('Ivory Silk Blouse'), findsNothing);
    });

    testWidgets('alur tambah: foto → review/crop → detail → simpan', (
      tester,
    ) async {
      await pumpCloset(tester);

      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();

      // 03 — belum ada foto, Continue mati.
      expect(find.text('Add to your closet'), findsOneWidget);
      expect(find.text('PHOTO TIPS'), findsOneWidget);
      final continueButton = find.byKey(const ValueKey('add-continue'));
      expect(tester.widget<PrimaryButton>(continueButton).onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('add-photo-surface')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('photo-camera')));
      await tester.pumpAndSettle();

      expect(find.text('Change photo'), findsOneWidget);

      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      // 11 — review & crop.
      expect(find.text('Review your photo'), findsOneWidget);
      expect(find.byKey(const ValueKey('crop-original')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('crop-square')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('crop-use-photo')));
      await tester.pumpAndSettle();

      // 04 — detail.
      expect(find.text('Item details'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('add-name')),
        'Silk Scarf',
      );
      await tester.enterText(
        find.byKey(const ValueKey('add-brand')),
        'Atelier',
      );
      await tester.enterText(find.byKey(const ValueKey('add-price')), '150000');
      await tester.tap(find.byKey(const ValueKey('add-category-bottoms')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('add-status-needsWash')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-status-needsWash')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();

      expect(find.text('43 ITEMS'), findsOneWidget);
      expect(find.text('Silk Scarf'), findsOneWidget);

      // Item baru tersimpan dengan warna & status yang dipilih.
      await tester.tap(find.text('Silk Scarf'));
      await tester.pumpAndSettle();
      expect(find.text('Bottoms'), findsOneWidget);
      expect(find.text('Ivory'), findsOneWidget);
      expect(find.text('Atelier'), findsOneWidget);
      // Harga dan cost per wear sama karena item belum pernah dipakai.
      expect(find.text('Rp 150.000'), findsNWidgets(2));
      expect(find.text('Needs washing'), findsOneWidget);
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
            wishlistRepositoryProvider.overrideWithValue(
              MemoryWishlistRepository(),
            ),
          ],
          child: const FitInApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your closet is still empty'), findsOneWidget);
      expect(find.text('Add your first piece'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-empty-carousel')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-empty-checklist')),
        findsOneWidget,
      );
      expect(find.text('GETTING STARTED'), findsOneWidget);
      expect(find.text('0 of 3 done'), findsOneWidget);
    });
  });
}
