import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Stat bar cokelat: 4 angka status yang selalu menjumlah (keputusan D1).
/// Di layar 360 ke bawah tiap grup mengecil sendiri lewat `FittedBox`.
class WardrobeSummary extends StatelessWidget {
  const WardrobeSummary({super.key, required this.stats});

  final WardrobeStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final groups = <({int value, String label})>[
      (value: stats.total, label: l.statsItems),
      (value: stats.ready, label: l.statsReady),
      (value: stats.needsWash, label: l.statsNeedsWash),
      (value: stats.inLaundry, label: l.statsInLaundry),
    ];

    return Semantics(
      container: true,
      label: groups.map((g) => '${g.value} ${g.label}').join(', '),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.ink4,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (var i = 0; i < groups.length; i++) ...[
              if (i > 0) const _Divider(),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Stat(value: groups[i].value, label: groups[i].label),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$value',
          style: AppType.cardTitle.copyWith(
            fontSize: 15,
            height: 20 / 15,
            color: AppColors.white,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppType.cardDetail.copyWith(
            fontSize: 10,
            height: 14 / 10,
            color: AppColors.accent5,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      color: AppColors.accent5.withValues(alpha: 0.28),
    );
  }
}
