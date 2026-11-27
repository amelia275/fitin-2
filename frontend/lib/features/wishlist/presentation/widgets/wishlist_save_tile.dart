import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_labels.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_verdict_pill.dart';

/// Kartu save 08/08e: foto 140, pill verdict, judul 2 baris, harga, meta.
class WishlistSaveTile extends StatelessWidget {
  const WishlistSaveTile({super.key, required this.save, required this.onTap});

  final WishlistSave save;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(14);
    final price = save.price == null ? '—' : formatRupiah(save.price!);

    return Semantics(
      button: true,
      label: '${save.name}. ${wishlistVerdictLabel(l, save)}. $price',
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.border1),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 140,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ItemPhoto(source: save.asset, cacheWidth: 500),
                      Positioned(
                        left: 8,
                        top: 8,
                        child: WishlistVerdictPill(save: save),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 34,
                        child: Text(
                          save.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.cardDetail.copyWith(
                            fontSize: 12,
                            height: 17 / 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF49372F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.chip.copyWith(
                          fontSize: 11,
                          height: 16 / 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        wishlistMetaLabel(l, save),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.cardDetail.copyWith(
                          fontSize: 9.5,
                          height: 13 / 9.5,
                          color: AppColors.label3,
                        ),
                      ),
                    ],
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

/// Tile `Save something` di akhir grid 08/08e.
class WishlistAddTile extends StatelessWidget {
  const WishlistAddTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      label: '${l.wishlistSaveSomething}. ${l.wishlistSaveSomethingDetail}',
      child: Material(
        color: AppColors.surface2,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            decoration: BoxDecoration(
              gradient: freshCardGradient,
              borderRadius: radius,
              border: Border.all(color: AppColors.accent6),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2D2C3)),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 18,
                      color: AppColors.accent1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.wishlistSaveSomething,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.chip.copyWith(
                      fontSize: 11.5,
                      height: 16 / 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF49372F),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.wishlistSaveSomethingDetail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 9.5,
                      height: 14 / 9.5,
                      color: AppColors.label3,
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
