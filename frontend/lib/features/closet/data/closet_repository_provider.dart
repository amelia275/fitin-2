import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/closet/data/closet_repository.dart';

/// Penyimpanan isi closet. Di test/pratinjau diganti `MemoryClosetRepository`
/// supaya tidak menyentuh disk.
final closetRepositoryProvider = Provider<ClosetRepository>(
  (ref) => LocalClosetRepository(),
);
