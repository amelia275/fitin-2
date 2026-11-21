import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// 08c — konfirmasi hapus save. `true` = user menekan `Remove`.
Future<bool?> showRemoveSaveSheet(BuildContext context, WishlistSave save) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim38,
    builder: (sheetContext) {
      final l = AppLocalizations.of(sheetContext);
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;

      return Container(
        padding: EdgeInsets.fromLTRB(24, 12, 24, 22 + bottomInset),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border1,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l.wishlistRemoveTitle,
              style: AppType.sectionTitle.copyWith(
                fontSize: 16,
                height: 22 / 16,
                color: AppColors.ink2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.wishlistRemoveBody(save.name),
              style: AppType.cardDetail.copyWith(
                fontSize: 11.5,
                height: 17 / 11.5,
                color: AppColors.support1,
              ),
            ),
            const SizedBox(height: 34),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    key: const ValueKey('wishlist-remove-keep'),
                    label: l.itemKeepIt,
                    expanded: false,
                    height: 44,
                    background: AppColors.white,
                    foreground: AppColors.ink4,
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: PrimaryButton(
                    key: const ValueKey('wishlist-remove-confirm'),
                    label: l.itemRemove,
                    expanded: false,
                    height: 44,
                    background: AppColors.destructive,
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
