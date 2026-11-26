import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Status konektivitas perangkat. `null` = belum terdeteksi.
/// Di lingkungan test (tanpa plugin) defaultnya online.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  try {
    final connectivity = Connectivity();
    await for (final results in connectivity.onConnectivityChanged) {
      yield results.any((result) => result != ConnectivityResult.none);
    }
  } catch (error) {
    debugPrint('Connectivity tidak tersedia: $error');
    yield true;
  }
});

final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).value ?? true;
});
