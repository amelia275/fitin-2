import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/data/onboarding_store.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

const _newUser = AuthSession(signedIn: false, onboardingDone: false);

Future<void> _pump(
  WidgetTester tester, {
  required AuthSession session,
  bool showSplash = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heroAutoAdvanceProvider.overrideWithValue(false),
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository(session)),
        onboardingStoreProvider.overrideWithValue(
          MemoryOnboardingStore(done: session.onboardingDone),
        ),
        profileRepositoryProvider.overrideWithValue(MemoryProfileRepository()),
        closetRepositoryProvider.overrideWithValue(MemoryClosetRepository()),
        wishlistRepositoryProvider.overrideWithValue(
          MemoryWishlistRepository(),
        ),
        wearLogRepositoryProvider.overrideWithValue(MemoryWearLogRepository()),
      ],
      child: FitInApp(initialLocation: '/auth', showSplash: showSplash),
    ),
  );
}

/// Melewati durasi tahan splash (3 detik) + animasi geser (620 ms).
Future<void> _skipSplash(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 3200));
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();
}

void main() {
  setUp(mockConnectivityChannels);

  testWidgets('splash tampil lama lalu slide ke welcome untuk pengguna baru', (
    tester,
  ) async {
    await _pump(tester, session: _newUser);
    await tester.pump();

    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);

    // Masih splash setelah 2 detik — durasi tahan sekarang 3 detik.
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);

    await _skipSplash(tester);

    expect(find.byKey(const ValueKey('splash-screen')), findsNothing);
    expect(find.text('Your closet, at a glance'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboard-skip')), findsOneWidget);
  });

  testWidgets('pengguna yang sudah onboarding tidak melihat welcome lagi', (
    tester,
  ) async {
    await _pump(
      tester,
      session: const AuthSession(signedIn: false, onboardingDone: true),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('splash-screen')), findsOneWidget);

    await _skipSplash(tester);

    expect(find.byKey(const ValueKey('splash-screen')), findsNothing);
    expect(find.text('Your closet, at a glance'), findsNothing);
    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
  });

  testWidgets('tanpa showSplash layar pertama langsung tampil', (tester) async {
    await _pump(
      tester,
      session: const AuthSession(signedIn: false, onboardingDone: true),
      showSplash: false,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('splash-screen')), findsNothing);
    expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
  });
}
