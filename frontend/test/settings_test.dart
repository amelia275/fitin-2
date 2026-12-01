import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/settings/application/notification_providers.dart';
import 'package:fitin_app/features/settings/data/notification_preferences.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpSettings(
  WidgetTester tester,
  String location, {
  NotificationPreferences? preferences,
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
          MemoryWishlistRepository(),
        ),
        profileRepositoryProvider.overrideWithValue(MemoryProfileRepository()),
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository()),
        notificationPreferencesRepositoryProvider.overrideWithValue(
          MemoryNotificationPreferencesRepository(preferences),
        ),
      ],
      child: FitInApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  testWidgets('tandai dicuci mengembalikan item ke Ready', (tester) async {
    await pumpSettings(tester, '/closet/item/itm-02');

    expect(find.text('Needs washing'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('item-mark-washed')));
    await tester.pumpAndSettle();

    expect(find.text('Mark as washed'), findsNWidgets(2));
    await tester.tap(find.byKey(const ValueKey('wash-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Item is ready to wear'), findsOneWidget);
    expect(find.text('Ready to wear'), findsOneWidget);
    expect(find.byKey(const ValueKey('item-mark-washed')), findsNothing);
  });

  testWidgets('preferensi notifikasi tersimpan', (tester) async {
    final repository = MemoryNotificationPreferencesRepository(
      const NotificationPreferences(),
    );
    await _usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          heroAutoAdvanceProvider.overrideWithValue(false),
          closetRepositoryProvider.overrideWithValue(
            MemoryClosetRepository(seedCloset()),
          ),
          wishlistRepositoryProvider.overrideWithValue(
            MemoryWishlistRepository(),
          ),
          profileRepositoryProvider.overrideWithValue(
            MemoryProfileRepository(),
          ),
          authRepositoryProvider.overrideWithValue(MemoryAuthRepository()),
          notificationPreferencesRepositoryProvider.overrideWithValue(
            repository,
          ),
        ],
        child: const FitInApp(initialLocation: '/settings/notifications'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Outfit reminders'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('notif-outfit')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();

    expect((await repository.load())!.outfit, isFalse);
  });

  testWidgets('banner offline tampil di shell saat dipratinjau', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      '/home',
      preferences: const NotificationPreferences(offlinePreview: true),
    );

    expect(find.text('Offline · changes will sync'), findsOneWidget);
  });
}
