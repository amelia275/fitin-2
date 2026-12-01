import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/router.dart';
import 'package:fitin_app/app/splash_gate.dart';
import 'package:fitin_app/app/theme/app_theme.dart';
import 'package:fitin_app/core/network/api_config.dart';

/// Akar aplikasi: tema, lokalisasi, dan router 5 tab.
class FitInApp extends ConsumerStatefulWidget {
  const FitInApp({
    super.key,
    this.initialLocation = '/home',
    this.extra,
    this.showSplash = false,
  });

  /// Dipakai widget test untuk langsung membuka tab tertentu.
  final String initialLocation;

  /// Data awal untuk route yang membutuhkan `extra` (mis. struk pembelian).
  final Object? extra;

  /// Tampilkan splash pembuka sebelum layar pertama. Test memakai default
  /// `false` supaya tidak perlu menunggu animasi.
  final bool showSplash;

  static const supportedLocales = <Locale>[Locale('id'), Locale('en')];

  @override
  ConsumerState<FitInApp> createState() => _FitInAppState();
}

class _FitInAppState extends ConsumerState<FitInApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(
      // Mode API selalu mulai dari layar masuk; token akan dicek ulang
      // oleh AuthNotifier setelah build selesai. Saat splash aktif, mulai
      // dari /welcome agar slide pertama mendarat di onboarding.
      initialLocation: widget.showSplash
          ? '/welcome'
          : (ApiConfig.isRemote ? '/auth' : widget.initialLocation),
      initialExtra: widget.extra,
      ref: ref,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FitIn',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      // Copy mengikuti Figma (Inggris). Terjemahan Indonesia sudah tersedia
      // di app_id.arb — ganti locale ini untuk memakainya.
      locale: const Locale('en'),
      supportedLocales: FitInApp.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Batasi skala teks agar layout Figma tidak pecah, tanpa mematikan
        // pengaturan aksesibilitas pengguna sepenuhnya.
        final scale = MediaQuery.textScalerOf(context)
            .clamp(minScaleFactor: 1, maxScaleFactor: 1.2);
        final content = MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child ?? const SizedBox.shrink(),
        );
        return widget.showSplash ? SplashGate(child: content) : content;
      },
    );
  }
}
