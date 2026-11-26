import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';

/// Menyimpan token dari callback OAuth lalu masuk ke Home.
class SocialCallbackScreen extends ConsumerStatefulWidget {
  const SocialCallbackScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<SocialCallbackScreen> createState() =>
      _SocialCallbackScreenState();
}

class _SocialCallbackScreenState extends ConsumerState<SocialCallbackScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _finish();
  }

  Future<void> _finish() async {
    try {
      await ref.read(authProvider.notifier).completeSocialLogin(widget.token);
      if (!mounted) return;
      context.go('/home');
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: _error == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppColors.accent1),
                    const SizedBox(height: 20),
                    Text(
                      'Memasukkan akun…',
                      style: AppType.support.copyWith(
                        color: AppColors.support1,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal masuk',
                      style: AppType.title.copyWith(color: AppColors.ink2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppType.support.copyWith(
                        color: AppColors.support1,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
