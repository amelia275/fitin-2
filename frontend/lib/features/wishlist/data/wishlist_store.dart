import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_actions.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository_provider.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_seed.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Satu sumber kebenaran untuk isi wishlist.
///
/// Seed 3 save hanya dipakai **sekali** ketika perangkat belum punya data.
/// Setiap mutasi (tambah, hapus, keep, beli) langsung disimpan, jadi keputusan
/// user tetap ada setelah aplikasi ditutup (PRD R-6.6).
class WishlistNotifier extends AsyncNotifier<List<WishlistSave>> {
  @override
  Future<List<WishlistSave>> build() async {
    final repository = ref.watch(wishlistRepositoryProvider);
    final stored = await repository.load();
    if (stored != null) return stored;

    final seeded = seedWishlist();
    await _save(seeded);
    return seeded;
  }

  List<WishlistSave> get _saves => state.value ?? const [];

  /// Save baru selalu muncul di posisi teratas.
  void add(WishlistSave save) {
    _remote((actions) => actions.addWishlist(save));
    _commit([save, ..._saves]);
  }

  void remove(String id) {
    _remote((actions) => actions.removeWishlist(id));
    _commit([
      for (final save in _saves)
        if (save.id != id) save,
    ]);
  }

  /// `Keep it anyway` (08j): tidak pernah ditandai skip lagi.
  void keepAnyway(String id) {
    _remote((actions) => actions.keepWishlist(id));
    _commit([
      for (final save in _saves)
        if (save.id == id) save.copyWith(keptAnyway: true) else save,
    ]);
  }

  /// Menyimpan hasil edit tanpa mengubah posisi di daftar.
  void replace(WishlistSave save) => _commit([
    for (final existing in _saves)
      if (existing.id == save.id) save else existing,
  ]);

  void _commit(List<WishlistSave> next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  void _remote(Future<void> Function(ApiActions actions) action) {
    if (!ApiConfig.isRemote) return;
    unawaited(
      action(
        ref.read(apiActionsProvider),
      ).catchError((Object error) => debugPrint('Aksi wishlist gagal: $error')),
    );
  }

  Future<void> _save(List<WishlistSave> saves) async {
    try {
      await ref.read(wishlistRepositoryProvider).save(saves);
    } catch (error) {
      // Penyimpanan gagal tidak boleh membuat UI crash; data tetap di memori.
      debugPrint('Gagal menyimpan wishlist: $error');
    }
  }
}
