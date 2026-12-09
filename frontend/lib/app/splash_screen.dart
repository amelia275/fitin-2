import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Layar pembuka: wordmark "fitin" masuk huruf demi huruf, dari blur ke tajam.
/// Tidak ada globe/icon — fokus penuh ke tipografi, seperti referensi splash
/// berbasis teks.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.entranceDuration = const Duration(milliseconds: 1600),
    this.progressDuration = const Duration(milliseconds: 3000),
  });

  /// Lama animasi masuk wordmark/tagline.
  final Duration entranceDuration;

  /// Lama progress bar mengisi. Samakan dengan durasi tahan gate.
  final Duration progressDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _word = 'fitin';

  late final AnimationController _entrance;
  late final AnimationController _progressController;
  late final List<Animation<double>> _letters;
  late final Animation<double> _tagline;
  late final Animation<Offset> _taglineSlide;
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

    _letters = [
      for (var i = 0; i < _word.length; i++)
        CurvedAnimation(
          parent: _entrance,
          curve: Interval(
            i * 0.085,
            i * 0.085 + 0.42,
            curve: Curves.easeOutCubic,
          ),
        ),
    ];
    _tagline = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.44, 0.86, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.44, 0.9, curve: Curves.easeOutCubic),
          ),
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
              top: -140,
              right: -110,
              child: _Glow(size: 320, color: AppColors.accent4),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _entrance,
                      builder: (context, _) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < _word.length; i++)
                              Opacity(
                                opacity: _letters[i].value,
                                child: Transform.translate(
                                  offset: Offset(
                                    0,
                                    (1 - _letters[i].value) * 18,
                                  ),
                                  child: ImageFiltered(
                                    imageFilter: ui.ImageFilter.blur(
                                      sigmaX: (1 - _letters[i].value) * 7,
                                      sigmaY: (1 - _letters[i].value) * 7,
                                    ),
                                    child: Text(
                                      _word[i],
                                      style: const TextStyle(
                                        fontFamily: AppType.family,
                                        fontSize: 64,
                                        height: 1,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -3,
                                        color: AppColors.ink1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    FadeTransition(
                      opacity: _tagline,
                      child: SlideTransition(
                        position: _taglineSlide,
                        child: Text(
                          l.splashTagline,
                          textAlign: TextAlign.center,
                          style: AppType.support.copyWith(
                            fontSize: 12.5,
                            color: AppColors.support1,
                          ),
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
                    width: 96,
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
          colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
