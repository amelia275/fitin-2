import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// CTA utama: 48 tinggi, radius 24, `#503A30`.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.expanded = true,
    this.height = AppSpace.buttonHeight,
    this.background = AppColors.ink4,
    this.foreground = AppColors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;
  final double height;

  /// Bisa diganti untuk aksi destruktif (05c: `Remove` memakai `#9E4A36`).
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(height / 2);
    final button = Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled ? background : AppColors.surface3,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: height,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  label,
                  style: AppType.cta.copyWith(
                    color: enabled ? foreground : AppColors.label4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
