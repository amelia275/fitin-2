import 'package:fitin_app/core/domain/wardrobe_stats.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';

/// Kontrak data Home. Implementasi HTTP menyusul saat backend siap;
/// widget hanya bergantung pada antarmuka ini.
abstract interface class HomeRepository {
  Future<HomeFeed> fetch();
}

/// Konten contoh yang mengikuti Figma `01/01a/01b`.
///
/// `stats` dan `recentItems` sengaja kosong: keduanya diisi `homeFeedProvider`
/// dari `closetProvider`, sehingga angka Home selalu sama dengan isi Closet
/// (keputusan D1) dan tidak pernah menjadi konstanta.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<HomeFeed> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return const HomeFeed(
      userName: 'Ayu',
      weatherLabel: '28°C humid',
      stats: WardrobeStats.empty(),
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
      // Angka wishlist selalu ditimpa homeFeedProvider dari wishlistProvider,
      // jadi default ikut kosong seperti perangkat baru.
      wishlist: WishlistSummary(
        count: 0,
        totalValue: 0,
        worthIt: 0,
        unchecked: 0,
        skip: 0,
        topAsset: '',
      ),
      stylist: StylistPrompt(
        place: 'Campus',
        time: '8am',
        weather: '28°C humid',
        suggestions: ['class', 'internship', 'dinner'],
      ),
      recentItems: [],
    );
  }
}
