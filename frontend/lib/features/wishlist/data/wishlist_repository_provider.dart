import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/network/api_repositories.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';

/// Penyimpanan wishlist. Di test/pratinjau diganti `MemoryWishlistRepository`
/// supaya tidak menyentuh disk.
final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => ApiConfig.isRemote
      ? ApiWishlistRepository(ref.watch(apiClientProvider))
      : LocalWishlistRepository(),
);
