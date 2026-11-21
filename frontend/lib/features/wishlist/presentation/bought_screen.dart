import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/wishlist/application/purchase_receipt.dart';

/// 08d — ringkasan setelah `I bought it`.
class BoughtScreen extends ConsumerWidget {
  const BoughtScreen({super.key, required this.receipt});

  final PurchaseReceipt? receipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final data = receipt;

    if (data == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: [
                const Spacer(),
                Text(
                  l.wishlistNotFoundTitle,
                  textAlign: TextAlign.center,
                  style: AppType.title.copyWith(color: AppColors.ink2),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l.wishlistBackToWishlist,
                  onPressed: () => context.go('/wishlist'),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      );
    }

    final price = data.price;
    final support = price == null
        ? l.wishlistBoughtSupportNoPrice(data.name)
        : l.wishlistBoughtSupportWithPrice(data.name, formatRupiah(price));
    final cost = data.costPerWear ?? price;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            8,
            AppSpace.screenMargin,
            24 + bottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  key: const ValueKey('bought-done'),
                  onTap: () => context.go('/wishlist'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Text(
                      l.wishlistBoughtDone.toUpperCase(),
                      style: AppType.badge.copyWith(color: AppColors.ink3),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 64),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface1,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent5),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 34,
                    color: AppColors.accent1,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l.wishlistBoughtTitle,
                textAlign: TextAlign.center,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                support,
                textAlign: TextAlign.center,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 30),

              // Ringkasan perubahan
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.border1),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: ItemPhoto(
                              source: data.asset,
                              cacheWidth: 240,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.cardDetail.copyWith(
                                  fontSize: 12.5,
                                  height: 17 / 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF49372F),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.wishlistBoughtMeta(
                                  closetCategoryLabel(l, data.category),
                                  l.statusReadyToWear,
                                ),
                                style: AppType.cardDetail.copyWith(
                                  fontSize: 10.5,
                                  height: 15 / 10.5,
                                  color: AppColors.support1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                price == null ? '—' : formatRupiah(price),
                                style: AppType.cardDetail.copyWith(
                                  fontSize: 10.5,
                                  height: 15 / 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.support2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border5),
                    _SummaryRow(
                      label: l.wishlistBoughtCloset,
                      value: l.wishlistBoughtItems(
                        data.closetBefore,
                        data.closetAfter,
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border5),
                    _SummaryRow(
                      label: l.wishlistBoughtWishlist,
                      value: l.wishlistBoughtSaves(
                        data.savesBefore,
                        data.savesAfter,
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border5),
                    _SummaryRow(
                      label: l.wishlistBoughtCostPerWear,
                      value: cost == null
                          ? '—'
                          : l.wishlistBoughtCpwStart(formatRupiah(cost)),
                      muted: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l.wishlistBoughtNote,
                style: AppType.cardDetail.copyWith(
                  fontSize: 10.5,
                  height: 15 / 10.5,
                  color: AppColors.label3,
                ),
              ),
              const SizedBox(height: 86),
              PrimaryButton(
                key: const ValueKey('bought-add-details'),
                label: l.wishlistBoughtAddDetails,
                height: 48,
                onPressed: () =>
                    context.go('/wishlist/bought/details', extra: receipt),
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  key: const ValueKey('bought-back'),
                  onTap: () => context.go('/wishlist'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.wishlistBackToWishlist,
                      style: AppType.cardDetail.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.label2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppType.cardDetail.copyWith(
                fontSize: 11,
                color: AppColors.ink4,
              ),
            ),
          ),
          Text(
            value,
            style: AppType.cardDetail.copyWith(
              fontSize: muted ? 10 : 11,
              height: 16 / 11,
              fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
              color: muted ? AppColors.label3 : AppColors.accent1,
            ),
          ),
        ],
      ),
    );
  }
}
