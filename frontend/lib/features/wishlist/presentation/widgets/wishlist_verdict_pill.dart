import 'package:flutter/material.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_labels.dart';

/// Pill verdict di kartu 08 (20 tinggi) dan foto detail 08a/08f/08j (22).
class WishlistVerdictPill extends StatelessWidget {
  const WishlistVerdictPill({
    super.key,
    required this.save,
    this.large = false,
  });

  final WishlistSave save;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = wishlistVerdictLabel(l, save).toUpperCase();
    // Figma hanya memberi garis pill pada versi besar di layar detail.
    final border = large ? wishlistVerdictBorder(save) : null;
    final height = large ? 22.0 : 20.0;

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: large ? 10 : 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: wishlistVerdictBackground(save),
        borderRadius: BorderRadius.circular(height / 2),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Text(
        wishlistVerdictShowsDot(save) ? '● $label' : label,
        maxLines: 1,
        style: AppType.badge.copyWith(
          fontSize: 9,
          height: 12 / 9,
          letterSpacing: 0.5,
          color: wishlistVerdictForeground(save),
        ),
      ),
    );
  }
}
