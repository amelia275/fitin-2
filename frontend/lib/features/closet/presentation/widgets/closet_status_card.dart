import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/domain/wardrobe_stats.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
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

    return AppCard(
      gradient: freshCardGradient,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.closetReality,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink4,
                  ),
                ),
              ),
              Text(
                '${stats.total}',
                style: AppType.statValue.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  color: AppColors.accent1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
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
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  if (stats.ready > 0)
                    Expanded(
                      flex: stats.ready,
                      child: Container(color: AppColors.readyDeep),
                    ),
                  if (stats.needsWash > 0)
                    Expanded(
                      flex: stats.needsWash,
                      child: Container(color: AppColors.washDeep),
                    ),
                  if (stats.inLaundry > 0)
                    Expanded(
                      flex: stats.inLaundry,
                      child: Container(color: AppColors.laundryDeep),
                    ),
                  if (stats.total == 0)
                    const Expanded(child: ColoredBox(color: AppColors.border3)),
                ],
              ),
            ),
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
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _background(status),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _ink(status).withValues(alpha: 0.16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: _ink(status),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              '$count',
              style: AppType.chip.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w700,
                color: _ink(status),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: AppType.chip.copyWith(
                fontSize: 11,
                height: 16 / 11,
                fontWeight: FontWeight.w600,
                color: _ink(status),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _ink(ItemStatus status) => switch (status) {
    ItemStatus.ready => AppColors.readyDeep,
    ItemStatus.needsWash => AppColors.washDeep,
    ItemStatus.inLaundry => AppColors.laundryDeep,
  };

  Color _background(ItemStatus status) => switch (status) {
    ItemStatus.ready => AppColors.readySoft,
    ItemStatus.needsWash => AppColors.washSoft,
    ItemStatus.inLaundry => AppColors.laundrySoft,
  };
}
