import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';
import 'package:fitin_app/features/profile/data/profile_cleanup.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

class FakeCleanup implements ProfileCleanup {
  bool called = false;

  @override
  Future<void> clearAll() async => called = true;
}

final _profile = UserProfile(joinedAt: DateTime(2025, 3, 1));

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpProfile(
  WidgetTester tester, {
  required ProfileRepository repository,
  required FakeCleanup cleanup,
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
        profileRepositoryProvider.overrideWithValue(repository),
        profileCleanupProvider.overrideWithValue(cleanup),
      ],
      child: const FitInApp(initialLocation: '/profile'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('data profil', () {
    test('JSON bolak-balik mempertahankan preferensi', () {
      final copy = UserProfile.fromJson(_profile.toJson());

      expect(copy.name, 'Ayu Prameswari');
      expect(copy.email, 'ayu.prameswari@gmail.com');
      expect(copy.notifications, isTrue);
      expect(copy.size, ProfileSize.m);
      expect(copy.initial, 'A');
      expect(copy.hasPassword, isTrue);
    });

    test('monogram mengikuti huruf pertama nama', () {
      final renamed = _profile.copyWith(name: 'Budi Santoso');
      expect(renamed.initial, 'B');
    });
  });

  group('layar 12', () {
    testWidgets('menampilkan identitas, statistik, dan 3 grup pengaturan', (
      tester,
    ) async {
      await pumpProfile(
        tester,
        repository: MemoryProfileRepository(_profile),
        cleanup: FakeCleanup(),
      );

      expect(find.text('Ayu Prameswari'), findsOneWidget);
      expect(find.text('ayu.prameswari@gmail.com'), findsOneWidget);
      expect(find.text('Member since Mar 2025'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(find.text('SESSION'), findsOneWidget);
      expect(find.text('Name & email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Currency'), findsOneWidget);
      expect(find.text('Size'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
      expect(find.text('Delete account'), findsOneWidget);
    });

    testWidgets('edit nama mengubah Home', (tester) async {
      final repository = MemoryProfileRepository(_profile);
      await pumpProfile(tester, repository: repository, cleanup: FakeCleanup());

      await tester.tap(find.byKey(const ValueKey('profile-edit')));
      await tester.pumpAndSettle();

      expect(find.text('Edit name & email'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Budi Santoso');
      await tester.tap(find.byKey(const ValueKey('profile-edit-save')));
      await tester.pumpAndSettle();

      expect(find.text('Budi Santoso'), findsOneWidget);
      expect((await repository.load())!.name, 'Budi Santoso');

      await tester.tap(find.byKey(const ValueKey('profile-back')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Budi'), findsWidgets);
    });

    testWidgets('notifikasi bisa dimatikan dan tersimpan', (tester) async {
      final repository = MemoryProfileRepository(_profile);
      await pumpProfile(tester, repository: repository, cleanup: FakeCleanup());

      expect(find.text('On'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('profile-notifications-switch')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Off'), findsOneWidget);
      expect((await repository.load())!.notifications, isFalse);
    });

    testWidgets('hapus akun meminta ketikan DELETE', (tester) async {
      final cleanup = FakeCleanup();
      await pumpProfile(
        tester,
        repository: MemoryProfileRepository(_profile),
        cleanup: cleanup,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('profile-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('profile-delete')));
      await tester.pumpAndSettle();

      expect(find.text('Delete account?'), findsOneWidget);
      final confirm = find.byKey(const ValueKey('profile-delete-confirm'));
      expect(tester.widget<PrimaryButton>(confirm).onPressed, isNull);

      await tester.enterText(find.byType(TextField).last, 'DELETE');
      await tester.pumpAndSettle();
      expect(tester.widget<PrimaryButton>(confirm).onPressed, isNotNull);

      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(cleanup.called, isTrue);
      expect(find.text('Account deleted'), findsOneWidget);
    });
  });
}
