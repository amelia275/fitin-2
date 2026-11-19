import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/home/data/home_repository.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Ganti dengan implementasi HTTP pada part backend.
final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => const MockHomeRepository(),
);

/// Konten Home yang relatif statis (hero, wishlist, prompt stylist).
final homeContentProvider = FutureProvider<HomeFeed>(
  (ref) => ref.watch(homeRepositoryProvider).fetch(),
);

/// Home = konten + angka closet yang **hidup**.
///
/// `stats` dan `recentItems` selalu diambil dari `closetProvider`, jadi
/// menambah item, mencuci, atau memakai item langsung terlihat di Home
/// tanpa memuat ulang seluruh feed.
final homeFeedProvider = Provider<AsyncValue<HomeFeed>>((ref) {
  final content = ref.watch(homeContentProvider);

  // Jangan tampilkan "closet kosong" saat data lokal belum selesai dibaca.
  if (ref.watch(closetLoadingProvider)) return const AsyncLoading();

  final stats = ref.watch(closetStatsProvider);
  final recent = ref.watch(recentClosetItemsProvider);

  return content.whenData(
    (feed) => feed.copyWith(
      stats: stats,
      recentItems: [
        for (final item in recent)
          RecentItem(name: item.name, asset: item.asset),
      ],
    ),
  );
});

/// Auto-advance hero dimatikan di widget test agar `pumpAndSettle` tidak
/// berputar mengikuti timer.
final heroAutoAdvanceProvider = Provider<bool>((ref) => true);
