import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Kartu ajakan ke AI Stylist + 3 brief cepat.
class StylistPromptCard extends StatelessWidget {
  const StylistPromptCard({
    super.key,
    required this.prompt,
    this.onSuggestionTap,
  });

  final StylistPrompt prompt;
  final ValueChanged<String>? onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSpace.radiusCard);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: radius,
        border: Border.all(color: AppColors.border5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 18,
                color: AppColors.accent1,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.stylistQuestion,
                  style: AppType.cardTitle.copyWith(color: AppColors.ink2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.stylistContext(prompt.place, prompt.time, prompt.weather),
            style: AppType.cardDetail.copyWith(
              fontSize: 12,
              color: AppColors.support1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final key in prompt.suggestions)
                _BriefChip(
                  label: _label(l, key),
                  onTap: onSuggestionTap == null
                      ? null
                      : () => onSuggestionTap!(key),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _label(AppLocalizations l, String key) => switch (key) {
    'class' => l.stylistChipClass,
    'internship' => l.stylistChipInternship,
    'dinner' => l.stylistChipDinner,
    _ => key,
  };
}

class _BriefChip extends StatelessWidget {
  const _BriefChip({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border5),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: AppType.chip.copyWith(
                fontSize: 11,
                color: AppColors.support2,
              ),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
