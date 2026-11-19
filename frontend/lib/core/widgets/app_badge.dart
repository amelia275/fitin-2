import 'package:flutter/widgets.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';

/// Status item dan verdict wishlist. Selalu membawa teks — warna saja
/// tidak boleh menjadi satu-satunya pembeda (aksesibilitas).
enum AppBadgeTone {
  ready,
  needsWash,
  inLaundry,
  worthIt,
  skip,
  unchecked,
  kept;

  Color get foreground => switch (this) {
    AppBadgeTone.ready => AppColors.accent1,
    AppBadgeTone.needsWash => AppColors.accent7,
    AppBadgeTone.inLaundry => AppColors.support1,
    AppBadgeTone.worthIt => AppColors.accent1,
    AppBadgeTone.skip => AppColors.destructive,
    AppBadgeTone.unchecked => AppColors.label1,
    AppBadgeTone.kept => AppColors.accent2,
  };

  Color get background => switch (this) {
    AppBadgeTone.ready => AppColors.accent4,
    AppBadgeTone.needsWash => AppColors.surface1,
    AppBadgeTone.inLaundry => AppColors.surface3,
    AppBadgeTone.worthIt => AppColors.accent4,
    AppBadgeTone.skip => AppColors.surface1,
    AppBadgeTone.unchecked => AppColors.surface3,
    AppBadgeTone.kept => AppColors.accent5,
  };

  Color get dot => switch (this) {
    AppBadgeTone.ready => AppColors.ready,
    AppBadgeTone.needsWash => AppColors.accent7,
    AppBadgeTone.inLaundry => AppColors.accent6,
    AppBadgeTone.worthIt => AppColors.accent1,
    AppBadgeTone.skip => AppColors.destructive,
    AppBadgeTone.unchecked => AppColors.label4,
    AppBadgeTone.kept => AppColors.accent2,
  };

  bool get outlined => this == AppBadgeTone.skip;
}

class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.label, required this.tone});

  final String label;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(999),
        border: tone.outlined
            ? Border.all(color: AppColors.destructive.withValues(alpha: 0.25))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: tone.dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label.toUpperCase(),
            style: AppType.badge.copyWith(color: tone.foreground),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
