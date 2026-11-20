import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Bar atas 05/05a/05b: tombol kembali bulat, label kapital, dan aksi kanan
/// opsional (chip `DELETE` di 05).
class ItemBackBar extends StatelessWidget {
  const ItemBackBar({
    super.key,
    required this.label,
    required this.onBack,
    this.trailing,
  });

  final String label;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: MaterialLocalizations.of(context).backButtonTooltip,
            child: Material(
              color: AppColors.surface3,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border1),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.chevron_left,
                    size: 20,
                    color: AppColors.ink3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.badge.copyWith(
                fontSize: 10,
                letterSpacing: 0.6,
                color: AppColors.ink3,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Chip `DELETE` di kanan atas 05.
class ItemDeleteChip extends StatelessWidget {
  const ItemDeleteChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border4),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.delete_outline,
                    size: 14,
                    color: AppColors.destructive,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label.toUpperCase(),
                    style: AppType.badge.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.6,
                      color: AppColors.destructive,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Foto besar 346×200 dengan badge ketersediaan dan toast `Wear logged`.
class ItemPhotoHero extends StatelessWidget {
  const ItemPhotoHero({super.key, required this.item, this.toastCount});

  final ClosetItem item;

  /// Bila tidak `null`, toast `Wear logged · N total` tampil di atas foto.
  final int? toastCount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tint = item.tint;
    Widget photo = ItemPhoto(source: item.asset, cacheWidth: 900);
    if (tint != null) {
      photo = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Color(tint).withValues(alpha: 0.65),
          BlendMode.color,
        ),
        child: photo,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            photo,
            Positioned(
              left: 10,
              top: 10,
              child: _AvailabilityBadge(
                label: closetStatusDetailLabel(l, item.status),
                background: closetStatusBackground(item.status),
                foreground: closetStatusForeground(item.status),
              ),
            ),
            if (toastCount != null)
              Positioned(
                left: 12,
                bottom: 12,
                child: WearLoggedToast(count: toastCount!),
              ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '● ${label.toUpperCase()}',
        style: AppType.badge.copyWith(
          fontSize: 9,
          height: 12 / 9,
          letterSpacing: 0.5,
          color: foreground,
        ),
        maxLines: 1,
      ),
    );
  }
}

/// Toast 05d di dalam foto: `✓ Wear logged · 13 total`.
class WearLoggedToast extends StatelessWidget {
  const WearLoggedToast({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.scrim,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check, size: 12, color: AppColors.white),
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).itemWearLoggedToast(count),
            style: AppType.badge.copyWith(
              fontSize: 10.5,
              height: 16 / 10.5,
              letterSpacing: 0,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan 346×58: blok `Wears` gelap + `Price` + `Cost per wear`.
class ItemSummaryCard extends StatelessWidget {
  const ItemSummaryCard({super.key, required this.item});

  final ClosetItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final price = item.price == null ? '—' : formatRupiah(item.price!);
    final cost = item.costPerWear == null
        ? '—'
        : formatRupiah(item.costPerWear!);
    final costLabel = item.startsAtFullPrice
        ? l.itemStartsAtLabel
        : l.itemCostPerWearLabel;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: AppColors.surface1,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border1),
        ),
        child: Row(
          children: [
            Container(
              width: 96,
              color: AppColors.ink4,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.wearsCount}',
                    style: AppType.title.copyWith(
                      fontSize: 27,
                      height: 33 / 27,
                      letterSpacing: -0.5,
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    l.itemWearsLabel,
                    style: AppType.badge.copyWith(
                      fontSize: 10.5,
                      height: 14 / 10.5,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                      color: AppColors.accent5,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _SummaryValue(
                value: price,
                label: l.itemPriceLabel,
                padding: const EdgeInsets.only(left: 22),
              ),
            ),
            Container(width: 1, height: 30, color: AppColors.border1),
            Expanded(
              child: _SummaryValue(
                value: cost,
                label: costLabel,
                padding: const EdgeInsets.only(left: 14, right: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.value,
    required this.label,
    required this.padding,
  });

  final String value;
  final String label;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.cardTitle.copyWith(
              fontSize: 15,
              height: 22 / 15,
              color: AppColors.ink4,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.badge.copyWith(
              fontSize: 10.5,
              height: 14 / 10.5,
              letterSpacing: 0,
              fontWeight: FontWeight.w500,
              color: AppColors.label3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar spesifikasi 05: Category / Color / Brand / Availability.
class ItemSpecList extends StatelessWidget {
  const ItemSpecList({super.key, required this.item});

  final ClosetItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final brand = item.brand?.trim() ?? '';
    final hasBrand = brand.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border1),
      ),
      child: Column(
        children: [
          _SpecRow(
            label: l.itemCategoryLabel,
            value: closetCategoryLabel(l, item.category),
          ),
          const _SpecDivider(),
          _SpecRow(label: l.itemColorLabel, value: item.colorName),
          const _SpecDivider(),
          _SpecRow(
            label: l.itemBrandLabel,
            value: hasBrand ? brand : '—',
            muted: !hasBrand,
          ),
          const _SpecDivider(),
          _AvailabilityRow(item: item),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.label,
    required this.value,
    this.muted = false,
  });

  final String label;
  final String value;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 158,
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.badge.copyWith(
                  fontSize: 10,
                  height: 14 / 10,
                  letterSpacing: 0.4,
                  color: AppColors.label2,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.cardDetail.copyWith(
                  fontSize: 12.5,
                  height: 18 / 12.5,
                  fontWeight: FontWeight.w500,
                  color: muted ? AppColors.label4 : AppColors.ink4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.item});

  final ClosetItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox(
              width: 158,
              child: Text(
                l.itemAvailabilityLabel.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.badge.copyWith(
                  fontSize: 10,
                  height: 14 / 10,
                  letterSpacing: 0.4,
                  color: AppColors.label2,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: closetStatusBackground(item.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    closetStatusDetailLabel(l, item.status),
                    maxLines: 1,
                    style: AppType.badge.copyWith(
                      fontSize: 10,
                      height: 14 / 10,
                      letterSpacing: 0,
                      color: closetStatusForeground(item.status),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecDivider extends StatelessWidget {
  const _SpecDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: AppColors.border5,
    );
  }
}
