import 'package:fitin_app/app/app.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/home/application/home_providers.dart';
import 'package:fitin_app/features/home/presentation/widgets/wardrobe_summary.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'connectivity_mock.dart';

/// Auto-advance hero dimatikan supaya `pumpAndSettle` tidak mengejar timer,
/// dan penyimpanan memakai memori agar test tidak menyentuh disk.
Future<void> pumpApp(WidgetTester tester) async {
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
      ],
      child: const FitInApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(mockConnectivityChannels);
  testWidgets('Home menampilkan sapaan, hero, dan stat 42/28/9/5', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.textContaining('Ayu'), findsWidgets);
    expect(find.text('Effortless chic'), findsOneWidget);

    final summary = find.byType(WardrobeSummary);
    for (final value in ['42', '28', '9', '5']) {
      expect(
        find.descendant(of: summary, matching: find.text(value)),
        findsOneWidget,
        reason: 'angka $value harus tampil di stat bar',
      );
    }

    expect(find.text('Rp 2.447.000'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ivory Silk Blouse'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ivory Silk Blouse'), findsOneWidget);
  });

  testWidgets('hero bisa digeser ke slide kedua', (tester) async {
    await pumpApp(tester);

    await tester.drag(find.byType(PageView), const Offset(-320, 0));
    await tester.pumpAndSettle();

    expect(find.text('One tote, 3 ways'), findsOneWidget);
  });

  testWidgets('dot ketiga membuka slide AI Stylist', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('hero-dot-0-2')));
    await tester.pumpAndSettle();

    expect(find.text('Styling 42 pieces'), findsOneWidget);
  });

  testWidgets('5 tab tampil dan Closet bisa dibuka', (tester) async {
    await pumpApp(tester);

    for (final label in [
      'Home',
      'Closet',
      'AI Stylist',
      'Wishlist',
      'Insights',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'tab "$label" harus ada');
    }

    await tester.tap(find.text('Closet').last);
    await tester.pumpAndSettle();

    expect(find.text('Your wardrobe'), findsOneWidget);
    expect(find.text('42 ITEMS'), findsOneWidget);
    expect(find.text('Effortless chic'), findsNothing);
  });

  testWidgets('state tab dipertahankan saat kembali ke Home', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Closet').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();

    expect(find.text('Effortless chic'), findsOneWidget);
  });
}
