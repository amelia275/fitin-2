import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';

/// Kartu permukaan FitIn dengan depth lembut dan opsi gradasi hangat.
///
/// Dipakai untuk memberi ritme visual tanpa mengubah copy atau data.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppSpace.radiusCard,
    this.gradient,
    this.color = AppColors.white,
    this.borderColor = AppColors.border1,
    this.shadow = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Gradient? gradient;
  final Color color;
  final Color? borderColor;
  final bool shadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      gradient: gradient,
      color: gradient == null ? color : null,
      borderRadius: BorderRadius.circular(radius),
      border: borderColor == null ? null : Border.all(color: borderColor!),
      boxShadow: shadow
          ? const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ]
          : null,
    );

    if (onTap == null) {
      return Container(padding: padding, decoration: decoration, child: child);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: padding,
          decoration: decoration,
          child: child,
        ),
      ),
    );
  }
}

/// Gradasi hangat siap pakai untuk kartu ringkasan.
const warmCardGradient = LinearGradient(
  colors: [AppColors.warmStart, AppColors.warmEnd],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Gradasi segar untuk kartu status ready.
const freshCardGradient = LinearGradient(
  colors: [AppColors.freshStart, AppColors.freshEnd],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
