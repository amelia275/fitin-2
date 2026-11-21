import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Ringkasan wishlist: jumlah save, total nilai, dan sebaran verdict.
class WishlistSummaryCard extends StatelessWidget {
  const WishlistSummaryCard({super.key, required this.wishlist, this.onTap});

  final WishlistSummary wishlist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(AppSpace.radiusCard);

    return Material(
      color: AppColors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: AppColors.border5),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: ItemPhoto(source: wishlist.topAsset, cacheWidth: 132),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.wishlistSaves(wishlist.count),
                      style: AppType.cardTitle.copyWith(color: AppColors.ink2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatRupiah(wishlist.totalValue),
                      style: AppType.chip.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.support2,
                      ),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.wishlistVerdicts(
                        wishlist.worthIt,
                        wishlist.unchecked,
                        wishlist.skip,
                      ),
                      style: AppType.cardDetail.copyWith(
                        fontSize: 11,
                        height: 15 / 11,
                        color: AppColors.label3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.label3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
