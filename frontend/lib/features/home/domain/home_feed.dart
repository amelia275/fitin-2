/// Model data untuk layar Home.
///
/// Sengaja bebas dari Flutter & l10n: copy diambil dari `AppLocalizations`
/// di lapisan presentasi, angka dari API/seed. Dengan begitu repository bisa
/// diganti dari mock ke HTTP tanpa mengubah widget.
library;

/// Jenis slide hero. Menentukan copy dan tujuan tap.
enum HeroKind { dailyEdit, wishlist, stylist }

class HeroSlide {
  const HeroSlide({
    required this.kind,
    required this.asset,
    required this.route,
    required this.scrimOpacity,
  });

  final HeroKind kind;
  final String asset;
  final String route;

  /// Kekuatan scrim gelap di atas foto (Figma: 0.26 / 0.34 / 0.46).
  final double scrimOpacity;
}

/// Empat angka status. Invariant (keputusan D1):
/// `ready + needsWash + inLaundry == total`.
class WardrobeStats {
  const WardrobeStats({
    required this.total,
    required this.ready,
    required this.needsWash,
    required this.inLaundry,
  });

  final int total;
  final int ready;
  final int needsWash;
  final int inLaundry;

  bool get isEmpty => total == 0;

  bool get isConsistent => ready + needsWash + inLaundry == total;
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
}
