import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_screen.dart';
import 'package:fitin_app/core/widgets/section_label.dart';

/// Layar sementara untuk tab yang belum dibangun.
/// Menampilkan apa yang akan datang agar progres tiap part terlihat.
class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({
    super.key,
    required this.title,
    required this.next,
  });

  final String title;
  final String next;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(title, style: AppType.title.copyWith(color: AppColors.ink1)),
          const SizedBox(height: 6),
          Text(
            l.foundationBody,
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface1,
              borderRadius: BorderRadius.circular(AppSpace.radiusCard),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(l.screenNextUp, color: AppColors.label2),
                const SizedBox(height: 8),
                Text(
                  next,
                  style: AppType.cardTitle.copyWith(color: AppColors.ink2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
