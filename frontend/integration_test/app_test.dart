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

  testWidgets('daftar akun baru lalu cek empty state dari API', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: FitInApp()));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Mode API selalu mulai dari layar masuk. Daftar akun baru supaya
    // hasilnya benar-benar kondisi perangkat baru (tanpa data demo).
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    final email = 'e2e-${DateTime.now().microsecondsSinceEpoch}@example.com';
    await tester.enterText(
      find.byKey(const ValueKey('auth-signup-name')),
      'New User',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-signup-email')),
      email,
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-signup-password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth-signup-confirm')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('auth-create')));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(find.text('Your closet is empty'), findsOneWidget);

    await tester.tap(find.text('Wishlist').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Nothing saved yet'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('0'), findsWidgets);
  });
}
