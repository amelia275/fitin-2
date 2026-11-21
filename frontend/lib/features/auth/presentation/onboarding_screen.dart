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

/// Onboarding 3 slide (belum ada di Figma; dibuat dengan token yang sama).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _assets = [
    'assets/images/hero_edit.png',
    'assets/images/hero_wishlist.png',
    'assets/images/hero_stylist.png',
  ];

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
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final titles = [l.onboardTitle1, l.onboardTitle2, l.onboardTitle3];
    final bodies = [l.onboardBody1, l.onboardBody2, l.onboardBody3];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                key: const ValueKey('onboard-skip'),
                onTap: _finish,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.screenMargin,
                    vertical: 12,
                  ),
                  child: Text(
                    l.onboardSkip,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 11.5,
                      color: AppColors.label3,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                key: const ValueKey('onboard-pages'),
                controller: _controller,
                onPageChanged: (index) => setState(() => _index = index),
                itemCount: _assets.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.screenMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 380,
                          child: ItemPhoto(source: _assets[index]),
                        ),
                      ),
                      const SizedBox(height: 34),
                      Text(
                        titles[index],
                        style: AppType.title.copyWith(color: AppColors.ink2),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        bodies[index],
                        style: AppType.support.copyWith(
                          color: AppColors.support1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _assets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Container(
                    width: i == _index ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? AppColors.accent1
                          : AppColors.border2,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ],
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
    );
  }
}
