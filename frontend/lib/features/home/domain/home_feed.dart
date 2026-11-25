/// Model data untuk layar Home.
///
/// Sengaja bebas dari Flutter & l10n: copy diambil dari `AppLocalizations`
/// di lapisan presentasi, angka dari API/seed. Dengan begitu repository bisa
/// diganti dari mock ke HTTP tanpa mengubah widget.
library;

import 'package:fitin_app/core/domain/wardrobe_stats.dart';

/// Jenis slide hero. Menentukan copy dan tujuan tap.
enum HeroKind { dailyEdit, wishlist, stylist }

class HeroSlide {
  const HeroSlide({
    required this.kind,
    required this.asset,
    required this.route,
    required this.scrimOpacity,
    this.eyebrow,
    this.title,
    this.cta,
  });

  final HeroKind kind;
  final String asset;
  final String route;

  /// Kekuatan scrim gelap di atas foto (Figma: 0.26 / 0.34 / 0.46).
  final double scrimOpacity;

  /// Copy opsional dari server `/home`; bila kosong carousel memakai copy
  /// lokal dari ARB (perilaku lama).
  final String? eyebrow;
  final String? title;
  final String? cta;

  HeroSlide copyWithServerCopy({String? eyebrow, String? title, String? cta}) {
    return HeroSlide(
      kind: kind,
      asset: asset,
      route: route,
      scrimOpacity: scrimOpacity,
      eyebrow: eyebrow ?? this.eyebrow,
      title: title ?? this.title,
      cta: cta ?? this.cta,
    );
  }
}

class WishlistSummary {
  const WishlistSummary({
    required this.count,
    required this.totalValue,
    required this.worthIt,
    required this.unchecked,
    required this.skip,
    required this.topAsset,
  });

  final int count;

  /// Integer rupiah, tanpa sen.
  final int totalValue;
  final int worthIt;
  final int unchecked;
  final int skip;
  final String topAsset;
}

class StylistPrompt {
  const StylistPrompt({
    required this.place,
    required this.time,
    required this.weather,
    required this.suggestions,
  });

  final String place;
  final String time;
  final String weather;
  final List<String> suggestions;
}

class RecentItem {
  const RecentItem({required this.name, required this.asset});

  final String name;
  final String asset;
}

class HomeFeed {
  const HomeFeed({
    required this.userName,
    required this.weatherLabel,
    required this.stats,
    required this.heroSlides,
    required this.wishlist,
    required this.stylist,
    required this.recentItems,
  });

  final String userName;

  /// Contoh: `28°C humid`.
  final String weatherLabel;
  final WardrobeStats stats;
  final List<HeroSlide> heroSlides;
  final WishlistSummary wishlist;
  final StylistPrompt stylist;
  final List<RecentItem> recentItems;

  /// Dipakai untuk menempelkan angka closet yang **hidup** ke konten statis
  /// (hero, wishlist, stylist) tanpa memuat ulang seluruh feed.
  HomeFeed copyWith({
    String? userName,
    String? weatherLabel,
    WardrobeStats? stats,
    List<HeroSlide>? heroSlides,
    WishlistSummary? wishlist,
    StylistPrompt? stylist,
    List<RecentItem>? recentItems,
  }) {
    return HomeFeed(
      userName: userName ?? this.userName,
      weatherLabel: weatherLabel ?? this.weatherLabel,
      stats: stats ?? this.stats,
      heroSlides: heroSlides ?? this.heroSlides,
      wishlist: wishlist ?? this.wishlist,
      stylist: stylist ?? this.stylist,
      recentItems: recentItems ?? this.recentItems,
    );
  }
}
