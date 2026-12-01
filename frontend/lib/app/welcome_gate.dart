import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';
import 'package:fitin_app/features/auth/data/onboarding_store.dart';
import 'package:fitin_app/features/auth/presentation/onboarding_screen.dart';

/// Isi route `/welcome`, ditampilkan di balik splash.
///
/// Kalau welcome sudah pernah diselesaikan (atau pengguna sudah punya sesi),
/// layar tujuan langsung dipilih saat splash masih menutup layar — sehingga
/// transisi slide hanya memperlihatkan layar masuk/Home, bukan onboarding.
/// Pemakaian pertama akan memperlihatkan tiga slide perkenalan aplikasi.
class WelcomeGate extends ConsumerStatefulWidget {
  const WelcomeGate({super.key});

  @override
  ConsumerState<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends ConsumerState<WelcomeGate> {
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final welcomeDone = await ref.read(onboardingStoreProvider).isDone();
    if (!mounted) return;

    // Pemakaian pertama tidak perlu menunggu sesi sama sekali. Menunggu
    // `authProvider.future` di sini bisa membuat layar menggantung di latar
    // warmStart (splash sudah hilang, onboarding belum tampil).
    if (!welcomeDone) {
      setState(() => _showOnboarding = true);
      return;
    }

    final session = await ref.read(authProvider.future);
    if (!mounted) return;
    context.go(session.signedIn ? '/home' : '/auth');
  }

  @override
  Widget build(BuildContext context) {
    if (!_showOnboarding) {
      return const ColoredBox(color: AppColors.warmStart);
    }
    return const OnboardingScreen();
  }
}
