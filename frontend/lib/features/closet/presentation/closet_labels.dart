import 'package:flutter/painting.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Copy kategori & status dipusatkan di sini supaya tab, tile, dan sheet
/// memakai istilah yang sama (dan tinggal ganti ARB untuk versi Indonesia).
String closetCategoryLabel(AppLocalizations l, ClosetCategory category) {
  return switch (category) {
    ClosetCategory.tops => l.closetTops,
    ClosetCategory.bottoms => l.closetBottoms,
    ClosetCategory.shoes => l.closetShoes,
    ClosetCategory.bags => l.closetBags,
    ClosetCategory.outerwear => l.closetOuterwear,
  };
}

String closetStatusLabel(AppLocalizations l, ItemStatus status) {
  return switch (status) {
    ItemStatus.ready => l.statusReady,
    ItemStatus.needsWash => l.statusNeedsWash,
    ItemStatus.inLaundry => l.statusInLaundry,
  };
}

/// Versi pendek untuk badge di tile (Figma: `READY`, `WASH`, `LAUNDRY`).
String closetStatusShortLabel(AppLocalizations l, ItemStatus status) {
  return switch (status) {
    ItemStatus.ready => l.statusReady,
    ItemStatus.needsWash => l.statusWash,
    ItemStatus.inLaundry => l.statusLaundry,
  };
}

/// Label panjang untuk badge detail item (05: `READY TO WEAR`).
String closetStatusDetailLabel(AppLocalizations l, ItemStatus status) {
  return switch (status) {
    ItemStatus.ready => l.statusReadyToWear,
    ItemStatus.needsWash => l.statusNeedsWashing,
    ItemStatus.inLaundry => l.statusInLaundry,
  };
}

Color closetStatusBackground(ItemStatus status) {
  return switch (status) {
    ItemStatus.ready => AppColors.accent1,
    ItemStatus.needsWash => AppColors.accent3,
    ItemStatus.inLaundry => AppColors.accent4,
  };
}

Color closetStatusForeground(ItemStatus status) {
  return switch (status) {
    ItemStatus.ready => AppColors.onAccent,
    ItemStatus.needsWash => AppColors.washInk,
    ItemStatus.inLaundry => AppColors.laundryInk,
  };
}
