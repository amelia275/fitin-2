import 'package:fitin_app/core/network/api_client.dart';
import 'package:fitin_app/core/network/api_exception.dart';
import 'package:fitin_app/core/network/api_mappers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/core/domain/wardrobe_stats.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/home/data/home_repository.dart';
import 'package:fitin_app/features/home/domain/home_feed.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

class ApiHomeRepository implements HomeRepository {
  const ApiHomeRepository(this._client);

  final ApiClient _client;

  static const _heroAssets = [
    'assets/images/hero_edit.png',
    'assets/images/hero_wishlist.png',
    'assets/images/hero_stylist.png',
  ];
  static const _scrims = [0.26, 0.34, 0.46];

  @override
  Future<HomeFeed> fetch() async {
    final data = apiData(await _client.get('/home'));
    final hero = data['hero'];
    final slides = <HeroSlide>[];
    if (hero is List) {
      for (var index = 0; index < hero.length && index < 3; index++) {
        final entry = hero[index];
        if (entry is! Map) continue;
        slides.add(
          HeroSlide(
            kind: const [
              HeroKind.dailyEdit,
              HeroKind.wishlist,
              HeroKind.stylist,
            ][index],
            asset: _heroAssets[index],
            route: (entry['route'] ?? '/home').toString(),
            scrimOpacity: _scrims[index],
            eyebrow: entry['eyebrow'] as String?,
            title: entry['title'] as String?,
            cta: entry['cta'] as String?,
          ),
        );
      }
    }

    final stylist = data['stylist_prompt'];
    final prompt = stylist is Map ? stylist : const <String, Object?>{};
    final wishlist = data['wishlist'];
    final wish = wishlist is Map ? wishlist : const <String, Object?>{};

    return HomeFeed(
      userName:
          (data['user'] is Map ? (data['user'] as Map)['name'] : data['user'])
              ?.toString() ??
          'Ayu',
      weatherLabel: (data['weather'] ?? '28°C humid').toString(),
      stats: WardrobeStats.empty(),
      heroSlides: slides.isEmpty
          ? const [
              HeroSlide(
                kind: HeroKind.dailyEdit,
                asset: 'assets/images/hero_edit.png',
                route: '/stylist',
                scrimOpacity: 0.26,
              ),
            ]
          : slides,
      wishlist: WishlistSummary(
        count: (wish['count'] as num?)?.toInt() ?? 0,
        totalValue: (wish['total_value'] as num?)?.toInt() ?? 0,
        worthIt: 0,
        unchecked: 0,
        skip: 0,
        topAsset: (wish['top_photo_url'] as String?) ?? '',
      ),
      stylist: StylistPrompt(
        place: (prompt['title'] ?? '').toString(),
        time: '',
        weather: (data['weather'] ?? '').toString(),
        suggestions: const [],
      ),
      recentItems: const [],
    );
  }
}

class ApiClosetRepository implements ClosetRepository {
  const ApiClosetRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ClosetItem>?> load() async {
    try {
      final payload = await _client.get('/closet?per_page=100');
      final items = apiList(payload).map(closetItemFromApi).toList();
      await _client.cache.writeList(
        'closet',
        items.map((item) => item.toJson()).toList(),
      );
      return items;
    } on ApiException {
      final cached = await _client.cache.readList('closet');
      return cached?.map(ClosetItem.fromJson).toList() ?? const [];
    }
  }

  @override
  Future<void> save(List<ClosetItem> items) async {
    // Mutasi ditangani langsung oleh ApiActions.
  }
}

class ApiWishlistRepository implements WishlistRepository {
  const ApiWishlistRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<WishlistSave>?> load() async {
    try {
      final payload = await _client.get('/wishlist?per_page=100');
      final saves = apiList(payload).map(wishlistSaveFromApi).toList();
      await _client.cache.writeList(
        'wishlist',
        saves.map((save) => save.toJson()).toList(),
      );
      return saves;
    } on ApiException {
      final cached = await _client.cache.readList('wishlist');
      return cached?.map(WishlistSave.fromJson).toList() ?? const [];
    }
  }

  @override
  Future<void> save(List<WishlistSave> saves) async {
    // Mutasi ditangani langsung oleh ApiActions.
  }
}

class ApiWearLogRepository implements WearLogRepository {
  const ApiWearLogRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<WearLog>> load() async {
    try {
      final payload = await _client.get('/closet/wears');
      final logs = [
        for (final json in apiList(payload))
          WearLog(
            id: (json['id'] ?? '').toString(),
            itemId: (json['itemId'] ?? '').toString(),
            wornAt:
                DateTime.tryParse((json['wornAt'] as String?) ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0),
            companionItemIds: [
              for (final id in (json['companionItemIds'] as List? ?? const []))
                if (id is String) id,
            ],
            note: json['note'] as String?,
          ),
      ];
      await _client.cache.writeList(
        'wears',
        logs.map((log) => log.toJson()).toList(),
      );
      return logs;
    } on ApiException {
      final cached = await _client.cache.readList('wears');
      return cached?.map(WearLog.fromJson).toList() ?? const [];
    }
  }

  @override
  Future<void> save(List<WearLog> logs) async {
    // Wear ditulis lewat POST /closet/{item}/wear.
  }
}

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile?> load() async {
    try {
      final payload = await _client.get('/profile');
      final data = apiData(payload);
      if (data.isEmpty) return null;
      final profile = userProfileFromApi(data);
      await _client.cache.writeMap('profile', profile.toJson());
      return profile;
    } on ApiException {
      final cached = await _client.cache.readMap('profile');
      return cached == null ? null : UserProfile.fromJson(cached);
    }
  }

  @override
  Future<void> save(UserProfile profile) async {
    // Update ditangani langsung oleh ApiActions.
  }
}

class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthSession?> load() async {
    // Token ada di shared_preferences, tapi field `_token` di client masih
    // kosong saat aplikasi baru start. Tanpa ini sesi lama selalu dianggap
    // signed-out dan Home diberi request tanpa header Authorization (401).
    await _client.loadToken();
    if (!_client.hasToken) return null;
    try {
      final payload = await _client.get('/auth/me');
      final data = apiData(payload);
      if (data.isEmpty) return null;
      return AuthSession(
        signedIn: true,
        email: (data['email'] ?? '').toString(),
        name: (data['name'] ?? '').toString(),
        provider: AuthProviderKind.email,
        onboardingDone: true,
      );
    } catch (_) {
      await _client.setToken(null);
      return null;
    }
  }

  @override
  Future<void> save(AuthSession session) async {
    // Token ditulis oleh ApiActions.login/register.
  }
}
