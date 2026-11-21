import 'package:flutter/painting.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Label pill verdict. `Keep it anyway` menimpa `SKIP` dengan `KEPT BY YOU`.
String wishlistVerdictLabel(AppLocalizations l, WishlistSave save) {
  if (save.showsKept) return l.wishlistVerdictKept;
  return switch (save.verdict) {
    WishlistVerdict.worthIt => l.wishlistVerdictWorthIt,
    WishlistVerdict.unchecked => l.wishlistVerdictUnchecked,
    WishlistVerdict.skip => l.wishlistVerdictSkip,
  };
}

Color wishlistVerdictBackground(WishlistSave save) {
  if (save.showsKept) return AppColors.accent4;
  return switch (save.verdict) {
    WishlistVerdict.worthIt => AppColors.accent1,
    WishlistVerdict.unchecked => AppColors.accent4,
    WishlistVerdict.skip => AppColors.surface3,
  };
}

Color wishlistVerdictForeground(WishlistSave save) {
  if (save.showsKept) return AppColors.accent1;
  return switch (save.verdict) {
    WishlistVerdict.worthIt => AppColors.onAccent,
    WishlistVerdict.unchecked => AppColors.laundryInk,
    WishlistVerdict.skip => AppColors.label3,
  };
}

Color? wishlistVerdictBorder(WishlistSave save) {
  if (save.showsKept) return AppColors.accent5;
  return switch (save.verdict) {
    WishlistVerdict.worthIt => null,
    WishlistVerdict.unchecked => AppColors.accent5,
    WishlistVerdict.skip => AppColors.border1,
  };
}

/// Figma hanya memberi titik verdict pada `WORTH IT`.
bool wishlistVerdictShowsDot(WishlistSave save) =>
    save.verdict == WishlistVerdict.worthIt && !save.showsKept;

/// `saved 5 days ago` / `saved 1 week ago` / `saved 1 month ago`.
String wishlistSavedLabel(
  AppLocalizations l,
  DateTime savedAt, {
  DateTime? now,
}) {
  final days = (now ?? DateTime.now()).difference(savedAt).inDays;
  if (days <= 0) return l.wishlistSavedToday;
  if (days < 7) return l.wishlistSavedDaysAgo(days);
  if (days < 30) return l.wishlistSavedWeeksAgo(days ~/ 7);
  return l.wishlistSavedMonthsAgo(days ~/ 30);
}

/// Baris meta di kartu 08.
String wishlistMetaLabel(AppLocalizations l, WishlistSave save) {
  if (save.showsKept) return l.wishlistMetaKept;
  return switch (save.verdict) {
    WishlistVerdict.worthIt => l.wishlistMetaPairs(save.pairingCount),
    WishlistVerdict.skip =>
      save.closestMatchName == null
          ? l.wishlistMetaUnchecked
          : l.wishlistMetaSimilar(save.closestMatchName!),
    WishlistVerdict.unchecked => l.wishlistMetaUnchecked,
  };
}

/// Label seksi saat filter aktif (08e: `SKIPPED`).
String wishlistSectionLabel(AppLocalizations l, WishlistFilter filter) {
  return switch (filter) {
    WishlistFilter.all => l.wishlistSectionSaves,
    WishlistFilter.worthIt => l.wishlistSectionWorthIt,
    WishlistFilter.unchecked => l.wishlistSectionUnchecked,
    WishlistFilter.skip => l.wishlistSectionSkipped,
  };
}
