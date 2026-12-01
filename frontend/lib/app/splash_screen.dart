import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Layar pembuka: wordmark FitIn dengan animasi masuk yang tenang.
///
/// Dipakai oleh [SplashGate]. Tidak punya navigasi sendiri supaya transisi
/// keluar bisa diatur pemanggil (slide khas aplikasi mobile).
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.entranceDuration = const Duration(milliseconds: 1300),
    this.progressDuration = const Duration(milliseconds: 3000),
  });

  /// Lama animasi masuk wordmark/badge.
  final Duration entranceDuration;

  /// Lama progress bar mengisi. Samakan dengan durasi tahan gate.
  final Duration progressDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _progressController;
  late final Animation<double> _markFade;
  late final Animation<double> _markScale;
  late final Animation<double> _wordFade;
  late final Animation<Offset> _wordSlide;
  late final Animation<double> _taglineFade;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: widget.entranceDuration,
    )..forward();
    _progressController = AnimationController(
      vsync: this,
      duration: widget.progressDuration,
    )..forward();

    _markFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0, 0.32, curve: Curves.easeOut),
    );
    _markScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _wordFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
    );
    _wordSlide = Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.1, 0.55, curve: Curves.easeOutCubic),
          ),
        );
    _taglineFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.28, 0.66, curve: Curves.easeOut),
    );
    _progress = CurvedAnimation(
      parent: _progressController,
      curve: const Interval(0.08, 0.96, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      key: const ValueKey('splash-screen'),
      color: AppColors.warmStart,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.warmStart, AppColors.warmEnd],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -110,
              right: -80,
              child: _Glow(size: 280, color: AppColors.accent4),
            ),
            Positioned(
              bottom: -130,
              left: -100,
              child: _Glow(size: 320, color: AppColors.accent5),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _markFade,
                      child: ScaleTransition(
                        scale: _markScale,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.72),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border4),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.cardShadow,
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.checkroom_rounded,
                            size: 32,
                            color: AppColors.accent1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeTransition(
                      opacity: _wordFade,
                      child: SlideTransition(
                        position: _wordSlide,
                        child: const Text(
                          'fitin',
                          style: TextStyle(
                            fontFamily: AppType.family,
                            fontSize: 48,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -2.2,
                            color: AppColors.ink1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _taglineFade,
                      child: Text(
                        l.splashTagline,
                        textAlign: TextAlign.center,
                        style: AppType.support.copyWith(
                          fontSize: 12.5,
                          color: AppColors.support1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 56 + bottomInset),
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => Container(
                    width: 64,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.accent5.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _progress.value,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.accent1,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
