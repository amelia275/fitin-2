import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/core/services/colour_detector.dart';
import 'package:fitin_app/core/services/photo_cropper.dart';
import 'package:fitin_app/core/services/photo_picker.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/insights/application/insights_providers.dart';
import 'package:fitin_app/features/insights/data/insights_seed.dart';
import 'package:fitin_app/features/wishlist/application/purchase_receipt.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

const _out = 'C:/Users/LENOVO/fitin/docs/preview';

class _PreviewPhotoPicker implements PhotoPicker {
  @override
  Future<String?> pick(PhotoSource source) async =>
      'assets/images/item_ivory_blouse.png';
}

class _PreviewCropper implements PhotoCropper {
  @override
  Future<String> crop({
    required String source,
    required Rect crop,
    required double areaAspect,
  }) async => source;
}

class _PreviewDetector implements ColourDetector {
  @override
  Future<DetectedColour?> detect(String source) async =>
      const DetectedColour(name: 'Ivory', colour: Color(0xFFEFE6DA));
}

Future<void> _loadFonts() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await loader.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        File(
          'C:/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
        ).readAsBytesSync().buffer.asByteData(),
      ),
    );
  await icons.load();
}

void main() {
  setUp(mockConnectivityChannels);
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
  }

  Future<GlobalKey> pumpApp(
    WidgetTester tester,
    String location, {
    ClosetRepository? closetRepository,
    WishlistRepository? wishlistRepository,
    WearLogRepository? wearLogRepository,
    DateTime? insightsNow,
    Object? extra,
    bool showSplash = false,
    List<Override> overrides = const [],
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            heroAutoAdvanceProvider.overrideWithValue(false),
            closetRepositoryProvider.overrideWithValue(
              closetRepository ?? MemoryClosetRepository(seedCloset()),
            ),
            wishlistRepositoryProvider.overrideWithValue(
              wishlistRepository ?? MemoryWishlistRepository(seedWishlist()),
            ),
            wearLogRepositoryProvider.overrideWithValue(
              wearLogRepository ?? MemoryWearLogRepository(),
            ),
            insightsNowProvider.overrideWithValue(
              insightsNow ?? DateTime(2026, 11, 28),
            ),
            photoPickerProvider.overrideWithValue(_PreviewPhotoPicker()),
            photoCropperProvider.overrideWithValue(_PreviewCropper()),
            colourDetectorProvider.overrideWithValue(_PreviewDetector()),
            ...overrides,
          ],
          child: FitInApp(
            initialLocation: location,
            extra: extra,
            showSplash: showSplash,
          ),
        ),
      ),
    );
    await settle(tester);
    return key;
  }

  Future<void> shoot(WidgetTester tester, GlobalKey key, String name) async {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    });
    File('$_out/$name.png').writeAsBytesSync(bytes!);
  }

  testWidgets('preview part 4', (tester) async {
    final key = await pumpApp(tester, '/closet');

    await tester.tap(find.text('Ivory Silk Blouse'));
    await settle(tester);
    await shoot(tester, key, 'item-05-detail');

    await tester.tap(find.byKey(const ValueKey('item-edit')));
    await settle(tester);
    await shoot(tester, key, 'item-05a-edit');

    await tester.tap(find.byKey(const ValueKey('edit-colour-adjust')));
    await settle(tester);
    await shoot(tester, key, 'item-04a-colour');
    await tester.tap(find.byKey(const ValueKey('colour-use-detected')));
    await settle(tester);
    await tester.tapAt(const Offset(195, 80));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.chevron_left).first);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('item-log-wear')));
    await settle(tester);
    await shoot(tester, key, 'item-05b-log-wear');

    await tester.ensureVisible(find.byKey(const ValueKey('wear-submit')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('wear-submit')));
    await settle(tester);
    await shoot(tester, key, 'item-05d-wear-logged');

    await tester.tap(find.text('DELETE'));
    await settle(tester);
    await shoot(tester, key, 'item-05c-delete');
  });

  testWidgets('preview part 4b', (tester) async {
    final key = await pumpApp(tester, '/closet');

    await tester.tap(find.text('Add item'));
    await settle(tester);
    await shoot(tester, key, 'item-03-add-photo');

    await tester.tap(find.byKey(const ValueKey('add-photo-surface')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('photo-camera')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('add-continue')));
    await settle(tester);
    await shoot(tester, key, 'item-11-review');

    await tester.tap(find.byKey(const ValueKey('crop-use-photo')));
    await settle(tester);
    await shoot(tester, key, 'item-04-details');
  });

  testWidgets('preview part 5a', (tester) async {
    final key = await pumpApp(tester, '/wishlist');
    await shoot(tester, key, 'wishlist-08-list');

    await tester.tap(find.byKey(const ValueKey('wishlist-filter-skip')));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08e-skip-filter');

    await tester.tap(find.byKey(const ValueKey('wishlist-filter-all')));
    await settle(tester);

    await tester.tap(find.text('Tan Leather Tote'));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08a-detail');

    await tester.tap(find.byKey(const ValueKey('wishlist-remove-save')));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08c-remove-sheet');
    await tester.tap(find.byKey(const ValueKey('wishlist-remove-keep')));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.chevron_left).first);
    await settle(tester);

    await tester.tap(find.text('Rose Pleated Trousers'));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08f-skip-detail');

    await tester.tap(find.byKey(const ValueKey('wishlist-keep-anyway')));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08j-kept');
  });

  testWidgets('preview part 5a empty', (tester) async {
    final key = await pumpApp(
      tester,
      '/wishlist',
      wishlistRepository: MemoryWishlistRepository(const []),
    );
    await shoot(tester, key, 'wishlist-08b-empty');
  });

  testWidgets('preview part 5b', (tester) async {
    final key = await pumpApp(tester, '/wishlist/new');
    await shoot(tester, key, 'wishlist-08g-form');

    await tester.enterText(
      find.byKey(const ValueKey('save-link-field')),
      'shop.example.com/rose-pleated',
    );
    await tester.enterText(
      find.byKey(const ValueKey('save-name-field')),
      'Rose Pleated Trousers',
    );
    await tester.enterText(
      find.byKey(const ValueKey('save-price-field')),
      '649000',
    );
    await settle(tester);
    await shoot(tester, key, 'wishlist-08g-filled');

    await tester.tap(find.byKey(const ValueKey('save-check-cta')));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08h-result');
  });

  testWidgets('preview part 10', (tester) async {
    final key = await pumpApp(tester, '/closet/item/itm-02/wash');
    await shoot(tester, key, 'item-wash-confirm');

    final settingsKey = await pumpApp(tester, '/settings/notifications');
    await shoot(tester, settingsKey, 'settings-notifications');
  });

  testWidgets('preview splash', (tester) async {
    const session = AuthSession(signedIn: false, onboardingDone: true);
    final key = await pumpApp(
      tester,
      '/auth',
      showSplash: true,
      overrides: [
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository(session)),
      ],
    );
    // Biarkan animasi masuk wordmark selesai, tanpa melewati durasi tahan.
    await tester.pump(const Duration(milliseconds: 2000));
    await shoot(tester, key, 'splash');
  });

  testWidgets('preview part 9', (tester) async {
    const session = AuthSession(signedIn: false, onboardingDone: true);
    final key = await pumpApp(
      tester,
      '/auth',
      overrides: [
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository(session)),
      ],
    );
    await shoot(tester, key, 'auth-sign-in');

    final onboardingKey = await pumpApp(
      tester,
      '/onboarding',
      overrides: [
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository(session)),
      ],
    );
    await shoot(tester, onboardingKey, 'onboarding-01');

    await tester.tap(find.byKey(const ValueKey('onboard-next')));
    await tester.pumpAndSettle();
    await settle(tester);
    await shoot(tester, onboardingKey, 'onboarding-02');

    await tester.tap(find.byKey(const ValueKey('onboard-next')));
    await tester.pumpAndSettle();
    await settle(tester);
    await shoot(tester, onboardingKey, 'onboarding-03');
  });

  testWidgets('preview part 8', (tester) async {
    final now = DateTime(2026, 11, 28);
    final items = seedCloset(now: now);
    final key = await pumpApp(
      tester,
      '/profile',
      wearLogRepository: MemoryWearLogRepository(seedWearLogs(now, items)),
      insightsNow: now,
    );
    await settle(tester);
    await shoot(tester, key, 'profile-12-account');
  });

  testWidgets('preview part 7', (tester) async {
    final key = await pumpApp(tester, '/stylist');
    await shoot(tester, key, 'stylist-06-brief');

    await tester.ensureVisible(find.byKey(const ValueKey('stylist-start')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('stylist-start')));
    await settle(tester);
    await shoot(tester, key, 'stylist-06a-generating');

    await tester.pump(const Duration(milliseconds: 2000));
    await settle(tester);
    await shoot(tester, key, 'stylist-07-look');

    await tester.tap(find.byKey(const ValueKey('stylist-wear-today')));
    await settle(tester);
    await shoot(tester, key, 'stylist-07a-logged');
  });

  testWidgets('preview part 6', (tester) async {
    final now = DateTime(2026, 11, 28);
    final items = seedCloset(now: now);
    final key = await pumpApp(
      tester,
      '/insights',
      wearLogRepository: MemoryWearLogRepository(seedWearLogs(now, items)),
      insightsNow: now,
    );
    await shoot(tester, key, 'insights-09');
  });

  testWidgets('preview part 6 empty', (tester) async {
    final now = DateTime(2026, 11, 28);
    final key = await pumpApp(tester, '/insights', insightsNow: now);
    await shoot(tester, key, 'insights-09a-empty');
  });

  testWidgets('preview empty states', (tester) async {
    ClosetRepository emptyCloset() => MemoryClosetRepository(const []);
    WishlistRepository emptyWishlist() => MemoryWishlistRepository(const []);

    var key = await pumpApp(
      tester,
      '/home',
      closetRepository: emptyCloset(),
      wishlistRepository: emptyWishlist(),
    );
    await shoot(tester, key, 'home-empty');

    key = await pumpApp(
      tester,
      '/closet',
      closetRepository: emptyCloset(),
      wishlistRepository: emptyWishlist(),
    );
    await shoot(tester, key, 'closet-02b-empty');

    key = await pumpApp(
      tester,
      '/stylist',
      closetRepository: emptyCloset(),
      wishlistRepository: emptyWishlist(),
    );
    await shoot(tester, key, 'stylist-empty-closet');

    key = await pumpApp(
      tester,
      '/wishlist',
      closetRepository: emptyCloset(),
      wishlistRepository: emptyWishlist(),
    );
    await shoot(tester, key, 'wishlist-08b-empty');
  });

  testWidgets('preview part 5c', (tester) async {
    const receipt = PurchaseReceipt(
      itemId: 'itm-bought',
      saveId: 'wsh-01',
      name: 'Tan Leather Tote',
      category: ClosetCategory.bags,
      colorName: 'Tan',
      colorHex: 0xFFB98C63,
      asset: 'assets/images/save_leather_tote.png',
      price: 1249000,
      closetBefore: 42,
      closetAfter: 43,
      savesBefore: 3,
      savesAfter: 2,
      costPerWear: 1249000,
    );

    final key = await pumpApp(tester, '/wishlist/bought', extra: receipt);
    await shoot(tester, key, 'wishlist-08d-bought');

    await tester.tap(find.byKey(const ValueKey('bought-add-details')));
    await settle(tester);
    await shoot(tester, key, 'wishlist-08i-details');
  });
}
