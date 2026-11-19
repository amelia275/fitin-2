import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Tiga item terakhir dipakai, foto 110×92 (Figma) yang melebar proporsional.
class RecentStrip extends StatelessWidget {
  const RecentStrip({super.key, required this.items, this.onItemTap});

  final List<RecentItem> items;
  final ValueChanged<RecentItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _RecentTile(
              item: items[i],
              onTap: onItemTap == null ? null : () => onItemTap!(items[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.item, this.onTap});

  final RecentItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: item.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpace.radiusCard),
              child: AspectRatio(
                aspectRatio: 110 / 92,
                child: Image.asset(
                  item.asset,
                  fit: BoxFit.cover,
                  cacheWidth: 330,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.name,
              style: AppType.cardDetail.copyWith(color: AppColors.ink2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
