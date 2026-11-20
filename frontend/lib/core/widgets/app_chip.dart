import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Chip filter / pilihan (kategori closet, mood stylist, filter wishlist).
/// Terpilih = pill gelap; tidak terpilih = permukaan lembut dengan garis.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.count,
    this.selectedBackground,
    this.selectedForeground,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;

  /// Dipakai chip availability di 05a supaya warna status tetap konsisten
  /// dengan badge dan pill Closet.
  final Color? selectedBackground;
  final Color? selectedForeground;

  @override
  Widget build(BuildContext context) {
    final text = count == null ? label : '$label $count';
    final background = selected
        ? (selectedBackground ?? AppColors.ink4)
        : AppColors.surface3;
    final foreground = selected
        ? (selectedForeground ?? AppColors.white)
        : AppColors.support2;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppSpace.radiusChip),
            border: Border.all(
              color: selected ? background : AppColors.border4,
            ),
          ),
          child: Text(
            text,
            style: AppType.chip.copyWith(color: foreground),
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
