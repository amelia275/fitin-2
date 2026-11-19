import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

import 'app_icons.dart';

/// Tab bar kaca 5 tab dengan aksi AI Stylist yang terangkat di tengah.
/// Geometri mengikuti Figma: kapsul 64 tinggi, inset 22, aksi 52×52
/// menonjol 20 px di atas kapsul.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _centerIndex = 2;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = <({String label, IconData icon})>[
      (label: l.navHome, icon: AppIcons.home),
      (label: l.navCloset, icon: AppIcons.closet),
      (label: l.navStylist, icon: AppIcons.stylist),
      (label: l.navWishlist, icon: AppIcons.wishlist),
      (label: l.navInsights, icon: AppIcons.insights),
    ];

    return SizedBox(
      height: AppSpace.navHeight + AppSpace.navRaised,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: AppSpace.navRaised,
            bottom: 0,
            child: const _Capsule(),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: AppSpace.navRaised,
            bottom: 0,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavTab(
                      label: items[i].label,
                      icon: items[i].icon,
                      active: i == currentIndex,
                      raised: i == _centerIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: _CenterAction(
                active: currentIndex == _centerIndex,
                onTap: () => onTap(_centerIndex),
                label: items[_centerIndex].label,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule();

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpace.navHeight / 2);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.ink4.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.glass,
              borderRadius: radius,
              border: Border.all(color: AppColors.border5),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.raised,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool raised;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink4 : AppColors.support1;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 9.5),
            SizedBox(
              height: AppSpace.navActivePillHeight,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (active && !raised)
                    Container(
                      width: AppSpace.navActivePill,
                      height: AppSpace.navActivePillHeight,
                      decoration: BoxDecoration(
                        color: AppColors.accent2.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          AppSpace.navActivePillHeight / 2,
                        ),
                      ),
                    ),
                  // Aksi tengah digambar terpisah agar bisa menonjol ke atas.
                  if (!raised)
                    Icon(icon, size: AppSpace.iconSize, color: color),
                ],
              ),
            ),
            const SizedBox(height: 2.5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.chip.copyWith(
                fontSize: 10,
                height: 14 / 10,
                letterSpacing: 0.1,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterAction extends StatelessWidget {
  const _CenterAction({
    required this.active,
    required this.onTap,
    required this.label,
  });

  final bool active;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: AppSpace.navAction,
          height: AppSpace.navAction,
          decoration: BoxDecoration(
            color: AppColors.ink4.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink4.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(
            AppIcons.stylist,
            size: AppSpace.iconSize,
            color: const Color(0xFFFFF7EB),
          ),
        ),
      ),
    );
  }
}
