import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Tombol sekunder: `Use detected`, `Keep it`, `Not this one`.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.expanded = true,
    this.foreground = AppColors.support2,
    this.background = AppColors.surface3,
    this.height = AppSpace.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;
  final Color foreground;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(height / 2);
    final button = Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: background,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.border4),
            ),
            alignment: Alignment.center,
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
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
