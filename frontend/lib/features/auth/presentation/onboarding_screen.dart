import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';

/// Welcome full-bleed 3 slide: foto penuh layar + tipografi di atasnya.
/// Copy, urutan slide, dan `ValueKey` tidak berubah dari versi sebelumnya.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  /// Foto baru yang akan dikirim user. Sampai file-nya ada, pakai fallback.
  static const _assets = [
    'assets/images/welcome_closet.png',
    'assets/images/welcome_flatlay.png',
    'assets/images/welcome_lifestyle.png',
  ];
  static const _fallback = [
    'assets/images/hero_edit.png',
    'assets/images/hero_wishlist.png',
    'assets/images/hero_stylist.png',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(authProvider.notifier).finishOnboarding();
    final signedIn = ref.read(authProvider).value?.signedIn ?? true;
    context.go(signedIn ? '/home' : '/auth');
  }

  void _next() {
    if (_index >= _assets.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final titles = [l.onboardTitle1, l.onboardTitle2, l.onboardTitle3];
    final bodies = [l.onboardBody1, l.onboardBody2, l.onboardBody3];

    return Scaffold(
      backgroundColor: AppColors.ink1,
      body: PageView.builder(
        key: const ValueKey('onboard-pages'),
        controller: _controller,
        onPageChanged: (index) => setState(() => _index = index),
        itemCount: _assets.length,
        itemBuilder: (context, index) {
          return _WelcomePage(
            index: index,
            currentIndex: _index,
            total: _assets.length,
            asset: _assets[index],
            fallback: _fallback[index],
            title: titles[index],
            body: bodies[index],
            skipLabel: l.onboardSkip,
            ctaLabel: index == _assets.length - 1
                ? l.onboardStart
                : l.onboardNext,
            bottomInset: bottomInset,
            onSkip: _finish,
            onNext: _next,
          );
        },
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.index,
    required this.currentIndex,
    required this.total,
    required this.asset,
    required this.fallback,
    required this.title,
    required this.body,
    required this.skipLabel,
    required this.ctaLabel,
    required this.bottomInset,
    required this.onSkip,
    required this.onNext,
  });

  final int index;
  final int currentIndex;
  final int total;
  final String asset;
  final String fallback;
  final String title;
  final String body;
  final String skipLabel;
  final String ctaLabel;
  final double bottomInset;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          asset,
          fit: BoxFit.cover,
          cacheWidth: 1100,
          errorBuilder: (_, _, _) => ItemPhoto(source: fallback),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0x33000000),
                Colors.transparent,
                Color(0xCC17110D),
              ],
              stops: [0, 0.35, 1],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.screenMargin,
              12,
              AppSpace.screenMargin,
              26 + bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'fitin',
                      style: AppType.heroTitle.copyWith(
                        fontSize: 22,
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      key: index == currentIndex
                          ? const ValueKey('onboard-skip')
                          : null,
                      onTap: onSkip,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          skipLabel,
                          style: AppType.cardDetail.copyWith(
                            fontSize: 11.5,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  '0${index + 1} / 0$total',
                  style: AppType.badge.copyWith(
                    color: AppColors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: AppType.heroTitle.copyWith(
                    fontSize: 30,
                    height: 1.14,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: AppType.support.copyWith(
                    color: AppColors.white.withValues(alpha: 0.82),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    for (var i = 0; i < total; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: i == index
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  key: index == currentIndex
                      ? const ValueKey('onboard-next')
                      : null,
                  label: ctaLabel,
                  onPressed: onNext,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
