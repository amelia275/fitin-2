import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/home/presentation/home_screen.dart';
import 'package:fitin_app/features/profile/application/profile_providers.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

const _signedOut = AuthSession(signedIn: false, onboardingDone: true);

Future<void> _usePhone(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

Future<void> pumpAuth(
  WidgetTester tester, {
  String location = '/auth',
  AuthSession session = _signedOut,
}) async {
  await _usePhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heroAutoAdvanceProvider.overrideWithValue(false),
        authRepositoryProvider.overrideWithValue(MemoryAuthRepository(session)),
        profileRepositoryProvider.overrideWithValue(MemoryProfileRepository()),
        closetRepositoryProvider.overrideWithValue(MemoryClosetRepository()),
        wishlistRepositoryProvider.overrideWithValue(
          MemoryWishlistRepository(),
        ),
        wearLogRepositoryProvider.overrideWithValue(MemoryWearLogRepository()),
      ],
      child: FitInApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  group('sesi auth', () {
    test('JSON bolak-balik mempertahankan provider & onboarding', () {
      final copy = AuthSession.fromJson(_signedOut.toJson());
      expect(copy.signedIn, isFalse);
      expect(copy.provider, AuthProviderKind.email);
      expect(copy.onboardingDone, isTrue);
    });

    test('sesi baru default masuk & onboarding selesai (demo)', () {
      const session = AuthSession();
      expect(session.signedIn, isTrue);
      expect(session.onboardingDone, isTrue);
    });
  });

  group('layar auth', () {
    testWidgets('tampilkan form masuk dan tombol sosial', (tester) async {
      await pumpAuth(tester);

      expect(find.text('fitin'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in to see what fits you.'), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-email')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-password')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-sign-in')), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.text('See how FitIn works'), findsOneWidget);
    });

    testWidgets('validasi inline sebelum masuk', (tester) async {
      await pumpAuth(tester);

      await tester.tap(find.byKey(const ValueKey('auth-sign-in')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('masuk dengan email & kata sandi membuka Home', (tester) async {
      await pumpAuth(tester);

      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'ayu@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-sign-in')));
      await tester.pumpAndSettle();

      expect(find.textContaining('ayu'), findsWidgets);
      expect(find.text('Welcome back'), findsNothing);
    });

    testWidgets('daftar akun baru', (tester) async {
      await pumpAuth(tester);

      await tester.tap(find.text('Create an account'));
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('auth-signup-name')),
        'Budi Santoso',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-signup-email')),
        'budi@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-signup-password')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-signup-confirm')),
        'password123',
      );
      expect(find.text('Budi Santoso'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('auth-create')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('auth-create')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.textContaining('Budi'), findsWidgets);
    });

    testWidgets('lupa sandi menampilkan konfirmasi', (tester) async {
      await pumpAuth(tester);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('auth-reset-email')),
        'ayu@example.com',
      );
      await tester.tap(find.byKey(const ValueKey('auth-send-reset')));
      await tester.pumpAndSettle();

      expect(find.text('Check your inbox'), findsOneWidget);
      expect(
        find.text('If that email has an account, a reset link is on its way.'),
        findsOneWidget,
      );
    });

    testWidgets('onboarding tiga slide berakhir di auth', (tester) async {
      await pumpAuth(tester, location: '/onboarding', session: _signedOut);

      expect(find.text('Your closet, at a glance'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboard-next')));
      await tester.pumpAndSettle();
      expect(find.text('Buy less, wear more'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboard-next')));
      await tester.pumpAndSettle();
      expect(find.text('Get dressed in one tap'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboard-next')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });
}
