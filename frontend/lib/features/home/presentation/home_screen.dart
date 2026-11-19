import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_badge.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/app_screen.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/core/widgets/section_label.dart';

/// Part 1: Home masih berupa pratinjau fondasi.
/// Part 2 akan mengganti isi berkas ini dengan hero carousel + modul Home.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const SectionLabel('Kamis, 19 November'),
          const SizedBox(height: 10),
          Text(
            l.foundationTitle,
            style: AppType.title.copyWith(color: AppColors.ink1),
          ),
          const SizedBox(height: 8),
          Text(
            l.foundationBody,
            style: AppType.support.copyWith(color: AppColors.support1),
          ),
          const SizedBox(height: 28),
          const SectionLabel('CHIP & FILTER'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              AppChip(label: 'All', count: 42, selected: true),
              AppChip(label: 'Tops'),
              AppChip(label: 'Bottoms'),
              AppChip(label: 'Bags'),
            ],
          ),
          const SizedBox(height: 24),
          const SectionLabel('STATUS & VERDICT'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              AppBadge(label: 'Ready', tone: AppBadgeTone.ready),
              AppBadge(label: 'Needs wash', tone: AppBadgeTone.needsWash),
              AppBadge(label: 'Worth it', tone: AppBadgeTone.worthIt),
              AppBadge(label: 'Skip', tone: AppBadgeTone.skip),
              AppBadge(label: 'Unchecked', tone: AppBadgeTone.unchecked),
            ],
          ),
          const SizedBox(height: 24),
          const SectionLabel('AKSI'),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: SecondaryButton(label: 'Use detected'),
              ),
              const SizedBox(width: AppSpace.gutter),
              Expanded(
                child: PrimaryButton(
                  label: 'Save colour',
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Add your first piece', onPressed: () {}),
          const SizedBox(height: 28),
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
                  l.homeNext,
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
