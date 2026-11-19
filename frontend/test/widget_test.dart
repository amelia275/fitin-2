import 'package:fitin_app/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: FitInApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('fondasi tampil: Home + 5 tab navigasi', (tester) async {
    await pumpApp(tester);

    // Judul fondasi Part 1.
    expect(find.text('Kerangka app siap'), findsOneWidget);

    // Kelima label tab ada di nav bar.
    for (final label in ['Home', 'Closet', 'AI Stylist', 'Wishlist', 'Insights']) {
      expect(find.text(label), findsWidgets, reason: 'tab "$label" harus ada');
    }
  });

  testWidgets('tap tab Closet berpindah layar', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Closet').last);
    await tester.pumpAndSettle();

    expect(find.text('Closet'), findsWidgets);
    expect(find.text('Kerangka app siap'), findsNothing);
  });

  testWidgets('state tab dipertahankan saat kembali ke Home', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Closet').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();

    expect(find.text('Kerangka app siap'), findsOneWidget);
  });
}
