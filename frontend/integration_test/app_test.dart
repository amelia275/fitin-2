import 'package:fitin_app/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';

/// E2E terhadap backend sungguhan.
///
/// Jalankan:
/// flutter test integration_test/app_test.dart -d chrome \
///   --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login lalu cek Home, Wishlist, dan Profile dari API', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: FitInApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Mode API selalu mulai dari layar masuk.
    await tester.enterText(
      find.byKey(const ValueKey('auth-email')),
      'ayu.prameswari@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-password')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('auth-sign-in')));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Wishlist'), findsWidgets);
    expect(find.text('0 saves'), findsNothing);

    await tester.tap(find.text('Wishlist').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.textContaining('Rp 2.447.000 in mind'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('42'), findsOneWidget);
    expect(find.text('86'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
