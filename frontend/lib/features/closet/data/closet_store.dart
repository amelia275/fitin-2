import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_actions.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/features/closet/data/closet_repository_provider.dart';
import 'package:fitin_app/features/closet/data/closet_seed.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Satu sumber kebenaran untuk isi closet.
///
/// Saat aplikasi dibuka, isi lemari dibaca dari penyimpanan lokal. Seed 42
/// item hanya dipakai **sekali** ketika perangkat belum punya data (data
/// demo); setelah itu yang tampil selalu item milik user. Setiap mutasi
/// langsung disimpan, jadi item hasil kamera tidak hilang saat app ditutup.
class ClosetNotifier extends AsyncNotifier<List<ClosetItem>> {
  @override
  Future<List<ClosetItem>> build() async {
    final repository = ref.watch(closetRepositoryProvider);
    final stored = await repository.load();
    if (stored != null) return stored;

    final seeded = seedCloset();
    // Ditulis sekali: kalau user menghapus semua item, demo tidak muncul lagi.
    await _save(seeded);
    return seeded;
  }

  List<ClosetItem> get _items => state.value ?? const [];

  /// Item baru selalu muncul di posisi teratas (PRD R-3.7).
  void add(ClosetItem item) {
    _remote((actions) => actions.addItem(item));
    _commit([item, ..._items]);
  }

  void remove(String id) {
    _remote((actions) => actions.removeItem(id));
    _commit([
      for (final item in _items)
        if (item.id != id) item,
    ]);
  }

  /// Menyimpan hasil edit (05a) tanpa mengubah posisi di daftar.
  /// Tidak dinamai `update` karena `AsyncNotifier` sudah punya method itu.
  void replace(ClosetItem item) {
    _remote((actions) => actions.updateItem(item));
    _commit([
      for (final existing in _items)
        if (existing.id == item.id) item else existing,
    ]);
  }

  /// Mencatat pemakaian: wears +1, `wears_since_wash` +1, lalu status
  /// mengikuti ambang kategori (PRD §8.2). Item di laundry tidak berubah.
  void markWorn(String id, {DateTime? on}) {
    final at = on ?? DateTime.now();
    _remote((actions) => actions.logWear(id, at));
    _commit([
      for (final item in _items)
        if (item.id == id) _afterWear(item, at) else item,
    ]);
  }

  /// Kembali ke ready dan reset penghitung cuci (R-4.8).
  void markWashed(String id) {
    _remote((actions) => actions.markWashed(id));
    _setStatus(id, ItemStatus.ready, resetWash: true);
  }

  void moveToLaundry(String id) => _setStatus(id, ItemStatus.inLaundry);

  void markReady(String id) =>
      _setStatus(id, ItemStatus.ready, resetWash: true);

  void _setStatus(String id, ItemStatus status, {bool resetWash = false}) {
    _commit([
      for (final item in _items)
        if (item.id == id)
          item.copyWith(
            status: status,
            wearsSinceWash: resetWash ? 0 : item.wearsSinceWash,
          )
        else
          item,
    ]);
  }

  void _commit(List<ClosetItem> next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  void _remote(Future<void> Function(ApiActions actions) action) {
    if (!ApiConfig.isRemote) return;
    unawaited(
      action(
        ref.read(apiActionsProvider),
      ).catchError((Object error) => debugPrint('Aksi closet gagal: $error')),
    );
  }

  Future<void> _save(List<ClosetItem> items) async {
    try {
      await ref.read(closetRepositoryProvider).save(items);
    } catch (error) {
      // Penyimpanan gagal tidak boleh membuat UI crash; data tetap di memori.
      debugPrint('Gagal menyimpan closet: $error');
    }
  }

  ClosetItem _afterWear(ClosetItem item, DateTime at) {
    final nextWears = item.wearsCount + 1;
    final nextSince = item.wearsSinceWash + 1;
    final threshold = item.category.washThreshold;

    final status = item.isInLaundry
        ? ItemStatus.inLaundry
        : (threshold != null && nextSince >= threshold)
        ? ItemStatus.needsWash
        : ItemStatus.ready;

    return item.copyWith(
      wearsCount: nextWears,
      wearsSinceWash: nextSince,
      lastWorn: at,
      status: status,
    );
  }
}
