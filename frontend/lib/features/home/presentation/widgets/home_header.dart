import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Baris atas Home: wordmark `fitin` + avatar profil.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.initial, this.onAvatarTap});

  final String initial;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'fitin',
          style: AppType.heroTitle.copyWith(
            fontSize: 18,
            height: 24 / 18,
            letterSpacing: -0.6,
            color: AppColors.ink1,
          ),
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: 'Profile',
          child: GestureDetector(
            onTap: onAvatarTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.accent4,
                shape: BoxShape.circle,
              ),
              child: Text(
                initial,
                style: AppType.cardTitle.copyWith(
                  fontSize: 12,
                  color: AppColors.accent1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
