import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/domain/wardrobe_stats.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Kartu "Closet Reality": tiga pill status dengan angka **hasil hitung**
/// dari daftar item (bukan konstanta), jadi selalu ikut berubah saat item
/// ditambah, dicuci, atau dipindah ke laundry.
class ClosetStatusCard extends StatelessWidget {
  const ClosetStatusCard({super.key, required this.stats});

  final WardrobeStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.closetReality,
            style: AppType.cardDetail.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.ink4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _StatusPill(
                key: const ValueKey('closet-pill-ready'),
                status: ItemStatus.ready,
                count: stats.ready,
              ),
              _StatusPill(
                key: const ValueKey('closet-pill-wash'),
                status: ItemStatus.needsWash,
                count: stats.needsWash,
              ),
              _StatusPill(
                key: const ValueKey('closet-pill-laundry'),
                status: ItemStatus.inLaundry,
                count: stats.inLaundry,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({super.key, required this.status, required this.count});

  final ItemStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = closetStatusLabel(l, status);

    return Semantics(
      label: '$count $label',
      excludeSemantics: true,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: closetStatusBackground(status),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: AppType.chip.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w600,
                color: closetStatusForeground(status),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppType.chip.copyWith(
                fontSize: 11,
                height: 16 / 11,
                fontWeight: FontWeight.w500,
                color: closetStatusForeground(status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
