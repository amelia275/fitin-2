import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan status "welcome sudah dilihat" secara lokal.
///
/// Di mode API, sesi tidak disimpan sebelum login (`ApiAuthRepository.save`
/// hanya menulis token). Tanpa penanda terpisah, layar welcome akan muncul
/// lagi setiap aplikasi dibuka sampai pengguna berhasil masuk.
class OnboardingStore {
  static const _key = 'auth.onboardingDone';

  Future<bool> isDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (error) {
      debugPrint('Status welcome tidak bisa dibaca: $error');
      return false;
    }
  }

  Future<void> markDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (error) {
      debugPrint('Status welcome tidak bisa disimpan: $error');
    }
  }
}

final onboardingStoreProvider = Provider<OnboardingStore>(
  (ref) => OnboardingStore(),
);

/// Pengganti in-memory untuk widget test (plugin prefs tidak tersedia).
class MemoryOnboardingStore implements OnboardingStore {
  MemoryOnboardingStore({this.done = false});

  bool done;

  @override
  Future<bool> isDone() async => done;

  @override
  Future<void> markDone() async => done = true;
}
