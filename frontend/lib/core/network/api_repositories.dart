import 'package:fitin_app/core/network/api_client.dart';
import 'package:fitin_app/core/network/api_mappers.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';
import 'package:fitin_app/features/closet/data/closet_repository.dart';
import 'package:fitin_app/features/closet/data/wear_log_repository.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/domain/wear_log.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';
import 'package:fitin_app/features/wishlist/data/wishlist_repository.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

class ApiClosetRepository implements ClosetRepository {
  const ApiClosetRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<ClosetItem>?> load() async {
    final payload = await _client.get('/closet?per_page=100');
    return apiList(payload).map(closetItemFromApi).toList();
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
    final payload = await _client.get('/wishlist?per_page=100');
    return apiList(payload).map(wishlistSaveFromApi).toList();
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
    final payload = await _client.get('/closet/wears');
    return [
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
    final payload = await _client.get('/profile');
    final data = apiData(payload);
    if (data.isEmpty) return null;
    return userProfileFromApi(data);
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
