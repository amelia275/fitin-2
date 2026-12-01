import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/auth/application/auth_providers.dart';

/// Welcome 3 slide. Bukan frame Figma, tapi memakai token yang sama.
/// Perilaku dan copy sengaja tidak berubah saat visual diperbarui.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  static const _assets = [
    'assets/images/hero_edit.png',
    'assets/images/hero_wishlist.png',
    'assets/images/hero_stylist.png',
  ];
  static const _accents = [
    AppColors.accent1,
    AppColors.worthItInk,
    AppColors.readyDeep,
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
    final imageHeight = (MediaQuery.sizeOf(context).height * 0.46).clamp(
      280.0,
      430.0,
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.warmStart, AppColors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screenMargin,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Text(
                      'fitin',
                      style: AppType.heroTitle.copyWith(
                        fontSize: 22,
                        color: AppColors.ink1,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      key: const ValueKey('onboard-skip'),
                      onTap: _finish,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border1),
                        ),
                        child: Text(
                          l.onboardSkip,
                          style: AppType.cardDetail.copyWith(
                            fontSize: 11.5,
                            color: AppColors.support1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  key: const ValueKey('onboard-pages'),
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemCount: _assets.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.screenMargin,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                right: -10,
                                top: -14,
                                child: Container(
                                  width: 96,
                                  height: 96,
                                  decoration: BoxDecoration(
                                    color: _accents[index].withValues(
                                      alpha: 0.14,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: AppCard(
                                  radius: 22,
                                  padding: EdgeInsets.zero,
                                  borderColor: null,
                                  child: Stack(
                                    children: [
                                      SizedBox(
                                        height: imageHeight,
                                        child: ItemPhoto(
                                          source: _assets[index],
                                          fit: BoxFit.cover,
                                          cacheWidth: 700,
                                        ),
                                      ),
                                      Positioned(
                                        left: 16,
                                        top: 16,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.white.withValues(
                                              alpha: 0.88,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            '0${index + 1} / 0${_assets.length}',
                                            style: AppType.badge.copyWith(
                                              color: AppColors.ink2,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.transparent,
                                                AppColors.ink1.withValues(
                                                  alpha: 0.28,
                                                ),
                                              ],
                                              begin: Alignment.center,
                                              end: Alignment.bottomCenter,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Text(
                            titles[index],
                            style: AppType.heroTitle.copyWith(
                              color: AppColors.ink1,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bodies[index],
                            style: AppType.support.copyWith(
                              color: AppColors.support1,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.screenMargin,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _assets.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          height: 4,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? _accents[i]
                                : AppColors.border2,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.screenMargin,
                  0,
                  AppSpace.screenMargin,
                  24 + bottomInset,
                ),
                child: PrimaryButton(
                  key: const ValueKey('onboard-next'),
                  label: _index == _assets.length - 1
                      ? l.onboardStart
                      : l.onboardNext,
                  onPressed: _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
