import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Tab kategori gaya Figma: teks + underline 3 px, bukan pill.
/// `null` = All. Bisa digeser horizontal kalau layar sempit.
class ClosetCategoryTabs extends StatelessWidget {
  const ClosetCategoryTabs({
    super.key,
    required this.selected,
    required this.total,
    required this.counts,
    required this.onSelected,
  });

  /// `null` = All.
  final ClosetCategory? selected;
  final int total;
  final Map<ClosetCategory, int> counts;
  final ValueChanged<ClosetCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return SizedBox(
      height: 40,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SizedBox(
              height: 1,
              child: ColoredBox(color: AppColors.hairline),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Tab(
                  key: const ValueKey('closet-tab-all'),
                  label: '${l.closetAll} $total',
                  selected: selected == null,
                  onTap: () => onSelected(null),
                ),
                for (final category in ClosetCategory.values)
                  _Tab(
                    key: ValueKey('closet-tab-${category.name}'),
                    label: closetCategoryLabel(l, category),
                    semanticCount: counts[category] ?? 0,
                    selected: selected == category,
                    onTap: () => onSelected(category),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticCount,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? semanticCount;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      maxLines: 1,
      style: AppType.chip.copyWith(
        fontSize: 12,
        height: 17 / 12,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? AppColors.ink4 : AppColors.support1,
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: semanticCount == null ? label : '$label, $semanticCount items',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                text,
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 3,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.ink4 : Colors.transparent,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
