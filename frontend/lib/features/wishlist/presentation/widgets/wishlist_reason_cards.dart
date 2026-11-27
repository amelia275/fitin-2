import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_card.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

BoxDecoration _cardDecoration({
  Color color = AppColors.surface2,
  Gradient? gradient,
}) {
  return BoxDecoration(
    gradient: gradient,
    color: gradient == null ? color : null,
    borderRadius: BorderRadius.circular(13),
    border: Border.all(color: AppColors.border1),
    boxShadow: const [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 14,
        offset: Offset(0, 5),
      ),
    ],
  );
}

Widget _thumb(String asset, double size, double radius) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: size,
      height: size,
      child: ItemPhoto(source: asset, cacheWidth: (size * 3).round()),
    ),
  );
}

/// 08a `WHY IT WORKS`: headline pairing, 3 foto, dan closest match.
class WishlistWhyWorksCard extends StatelessWidget {
  const WishlistWhyWorksCard({super.key, required this.save});

  final WishlistSave save;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final thumbs = save.pairingAssets.take(3).toList();
    final more = save.pairingCount - thumbs.length;
    final closest = save.closestMatchName;
    final age = save.closestMatchAgeYears;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(gradient: freshCardGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wishlistPairsHeadline(save.pairingCount),
            style: AppType.cardDetail.copyWith(
              fontSize: 12.5,
              height: 17 / 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.worthItInk,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < thumbs.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                _thumb(thumbs[i], 38, 9),
              ],
              if (more > 0) ...[
                const SizedBox(width: 10),
                Text(
                  l.wishlistPairsMore(more),
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10.5,
                    height: 15 / 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.support2,
                  ),
                ),
              ],
            ],
          ),
          if (closest != null && age != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1, color: AppColors.border5),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 12,
                  color: AppColors.label3,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.wishlistClosestAge(closest, age),
                    style: AppType.cardDetail.copyWith(
                      fontSize: 10.5,
                      height: 15 / 10.5,
                      color: AppColors.support2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 08f/08j `WHY IT'S A SKIP` / `WHY WE FLAGGED IT`.
class WishlistWhySkipCard extends StatelessWidget {
  const WishlistWhySkipCard({super.key, required this.save});

  final WishlistSave save;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final closest = save.closestMatchName;
    final worn = save.closestMatchWornCount;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(color: AppColors.skipSoft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wishlistSkipHeadline,
            style: AppType.cardDetail.copyWith(
              fontSize: 12.5,
              height: 17 / 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.skipInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.wishlistSkipBody(closest ?? save.name),
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              height: 15 / 10.5,
              color: AppColors.support2,
            ),
          ),
          if (closest != null && worn != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1, color: AppColors.border5),
            const SizedBox(height: 8),
            Row(
              children: [
                _thumb(save.asset, 28, 7),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.wishlistClosestWorn(closest, worn),
                    style: AppType.cardDetail.copyWith(
                      fontSize: 10,
                      height: 15 / 10,
                      color: AppColors.label3,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 08f `INSTEAD OF BUYING`: 3 paduan yang sudah dimiliki.
class WishlistInsteadCard extends StatelessWidget {
  const WishlistInsteadCard({super.key, required this.save});

  final WishlistSave save;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final thumbs = save.insteadAssets.take(3).toList();

    return Container(
      height: 74,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(gradient: freshCardGradient),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l.wishlistInsteadHeadline(save.insteadPairingCount),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 11.5,
                    height: 16 / 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.wishlistInsteadBody,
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
          const SizedBox(width: 12),
          Row(
            children: [
              for (var i = 0; i < thumbs.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                _thumb(thumbs[i], 30, 7),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 08j `WHAT HAPPENS NOW`.
class WishlistKeptNoteCard extends StatelessWidget {
  const WishlistKeptNoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(color: AppColors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wishlistKeptHeadline,
            style: AppType.cardDetail.copyWith(
              fontSize: 11.5,
              height: 16 / 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.wishlistKeptBody,
            style: AppType.cardDetail.copyWith(
              fontSize: 9.5,
              height: 13 / 9.5,
              color: AppColors.label3,
            ),
          ),
        ],
      ),
    );
  }
}

/// 08a `COST PER WEAR`: proyeksi per pakai + harga sekali.
class WishlistCostCard extends StatelessWidget {
  const WishlistCostCard({super.key, required this.save});

  final WishlistSave save;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cost = save.projectedCostPerWear;
    final carries = save.carriesPerWeek;
    final price = save.price;

    return Container(
      height: 74,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(gradient: warmCardGradient),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  cost == null ? '—' : formatRupiah(cost),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.statValue.copyWith(
                    fontSize: 18,
                    height: 24 / 18,
                    color: AppColors.ink2,
                  ),
                ),
                if (cost != null && carries != null)
                  Text(
                    l.wishlistCostPerWearLabel(carries),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.cardDetail.copyWith(
                      fontSize: 10,
                      height: 14 / 10,
                      color: AppColors.support1,
                    ),
                  ),
              ],
            ),
          ),
          if (price != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatRupiah(price),
                  maxLines: 1,
                  style: AppType.chip.copyWith(
                    fontSize: 12,
                    height: 18 / 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink4,
                  ),
                ),
                Text(
                  l.wishlistPriceOnce,
                  maxLines: 1,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 9.5,
                    height: 13 / 9.5,
                    color: AppColors.label3,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Detail untuk save yang belum dicek (tidak ada frame khusus di Figma).
class WishlistUncheckedCard extends StatelessWidget {
  const WishlistUncheckedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wishlistUncheckedHeadline,
            style: AppType.cardDetail.copyWith(
              fontSize: 12.5,
              height: 17 / 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.wishlistUncheckedBody,
            style: AppType.cardDetail.copyWith(
              fontSize: 10.5,
              height: 15 / 10.5,
              color: AppColors.support2,
            ),
          ),
        ],
      ),
    );
  }
}
