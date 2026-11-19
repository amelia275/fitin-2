import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/home/data/home_repository.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Ganti dengan implementasi HTTP pada part backend.
final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => const MockHomeRepository(),
);

final homeFeedProvider = FutureProvider<HomeFeed>(
  (ref) => ref.watch(homeRepositoryProvider).fetch(),
);

/// Auto-advance hero dimatikan di widget test agar `pumpAndSettle` tidak
/// berputar mengikuti timer.
final heroAutoAdvanceProvider = Provider<bool>((ref) => true);
