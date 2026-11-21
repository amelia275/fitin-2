import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';

/// Penyimpanan wishlist. Di test/pratinjau diganti `MemoryWishlistRepository`
/// supaya tidak menyentuh disk.
final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => LocalWishlistRepository(),
);
