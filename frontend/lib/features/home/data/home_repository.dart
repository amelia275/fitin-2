import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Kontrak data Home. Implementasi HTTP menyusul saat backend siap;
/// widget hanya bergantung pada antarmuka ini.
abstract interface class HomeRepository {
  Future<HomeFeed> fetch();
}

/// Data contoh yang mengikuti Figma `01/01a/01b` + keputusan D1
/// (42 = 28 ready + 9 needs wash + 5 in laundry).
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<HomeFeed> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return const HomeFeed(
      userName: 'Ayu',
      weatherLabel: '28°C humid',
      stats: WardrobeStats(total: 42, ready: 28, needsWash: 9, inLaundry: 5),
      heroSlides: [
        HeroSlide(
          kind: HeroKind.dailyEdit,
          asset: 'assets/images/hero_edit.png',
          route: '/closet',
          scrimOpacity: 0.26,
        ),
        HeroSlide(
          kind: HeroKind.wishlist,
          asset: 'assets/images/hero_wishlist.png',
          route: '/wishlist',
          scrimOpacity: 0.34,
        ),
        HeroSlide(
          kind: HeroKind.stylist,
          asset: 'assets/images/hero_stylist.png',
          route: '/stylist',
          scrimOpacity: 0.46,
        ),
      ],
      wishlist: WishlistSummary(
        count: 3,
        totalValue: 2447000,
        worthIt: 1,
        unchecked: 1,
        skip: 1,
        topAsset: 'assets/images/wishlist_tote.png',
      ),
      stylist: StylistPrompt(
        place: 'Campus',
        time: '8am',
        weather: '28°C humid',
        suggestions: ['class', 'internship', 'dinner'],
      ),
      recentItems: [
        RecentItem(
          name: 'Ivory Silk Blouse',
          asset: 'assets/images/item_blouse.png',
        ),
        RecentItem(
          name: 'Rose Wide-Leg',
          asset: 'assets/images/item_trousers.png',
        ),
        RecentItem(
          name: 'Court Sneakers',
          asset: 'assets/images/item_sneakers.png',
        ),
      ],
    );
  }
}
