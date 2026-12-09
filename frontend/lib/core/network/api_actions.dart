import 'package:fitin_app/core/network/api_client.dart';
import 'package:fitin_app/core/network/api_mappers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/stylist/domain/stylist_look.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';

/// Aksi mutasi yang dikirim ke API saat mode remote aktif.
class ApiActions {
  const ApiActions(this._client);

  final ApiClient _client;

  Future<Map<String, Object?>> login({
    required String email,
    required String password,
  }) async {
    final payload = await _client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    final data = _data(payload);
    await _client.setToken(_tokenFrom(payload));
    return data;
  }

  Future<Map<String, Object?>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final payload = await _client.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
    });
    final data = _data(payload);
    await _client.setToken(_tokenFrom(payload));
    return data;
  }

  Future<void> registerDevice({
    required String platform,
    required String token,
  }) => _client.post('/devices', {'platform': platform, 'token': token});

  Future<void> signOut() => _client.setToken(null);

  Future<String> socialRedirect(String provider) async {
    final payload = await _client.get('/auth/social/$provider/redirect');
    final data = _data(payload);
    return (data['url'] as String?) ?? '';
  }

  Future<void> addItem(ClosetItem item) async {
    final payload = await _client.post('/closet', {
      'name': item.name,
      'category': item.category.name,
      'brand': item.brand,
      'price': item.price,
      'color_hex': _hex(item.colorHex),
      'color_name': item.colorName,
      'status': _status(item.status),
    });

    // Foto hasil kamera ada di perangkat, bukan di server. Tanpa upload ini
    // item masuk Closet tapi photo_url tetap null di perangkat lain.
    if (item.photoIsFile) {
      final id = _data(payload)['id']?.toString();
      if (id != null && id.isNotEmpty) {
        await _client.upload('/closet/$id/photos', 'photo', item.asset);
      }
    }
  }

  Future<void> updateItem(ClosetItem item) =>
      _client.patch('/closet/${item.id}', {
        'name': item.name,
        'category': item.category.name,
        'brand': item.brand,
        'price': item.price,
        'color_hex': _hex(item.colorHex),
        'color_name': item.colorName,
        'status': _status(item.status),
      });

  Future<void> removeItem(String id) => _client.delete('/closet/$id');

  Future<void> logWear(String itemId, DateTime? on) => _client.post(
    '/closet/$itemId/wear',
    {'worn_on': (on ?? DateTime.now()).toIso8601String().substring(0, 10)},
  );

  Future<void> markWashed(String itemId) =>
      _client.post('/closet/$itemId/wash');

  Future<String> addWishlist(WishlistSave save) async {
    final payload = await _client.post('/wishlist', {
      'name': save.name,
      'category': save.category.name,
      'price': save.price,
      'url': save.sourceUrl,
      'color_name': save.colorName,
    });
    return (_data(payload)['id'] ?? '').toString();
  }

  Future<Map<String, Object?>> linkPreview(String url) async {
    final payload = await _client.post('/wishlist/link-preview', {'url': url});
    final data = _data(payload);
    return data['data'] is Map
        ? Map<String, Object?>.from(data['data'] as Map)
        : const {};
  }

  Future<void> wishlistPhotoFromUrl(String saveId, String url) =>
      _client.post('/wishlist/$saveId/photo-from-url', {'url': url});

  Future<void> removeWishlist(String id) => _client.delete('/wishlist/$id');

  Future<void> keepWishlist(String id) =>
      _client.patch('/wishlist/$id', {'kept_anyway': true});

  Future<Map<String, Object?>> buyWishlist(String id) async {
    final payload = await _client.post('/wishlist/$id/buy');
    return _data(payload);
  }

  Future<void> updateProfile(Map<String, Object?> data) =>
      _client.patch('/profile', data);

  Future<void> wearLook(int lookId) =>
      _client.post('/stylist/looks/$lookId/wear');

  Future<List<StylistLook>> composeLooks({
    required String brief,
    required String mood,
  }) async {
    final payload = await _client.post('/stylist/compose', {
      'brief': brief,
      'mood': mood,
    });
    final data = _data(payload);
    final looks = data['looks'];
    if (looks is! List) return const [];
    return [
      for (final entry in looks)
        if (entry is Map) stylistLookFromApi(Map<String, Object?>.from(entry)),
    ];
  }

  /// Backend meletakkan token di root respons (`{data: {...}, token: ...}`),
  /// bukan di dalam `data`. `_data` sengaja membongkar `data` untuk mapper,
  /// jadi token harus diambil langsung dari payload sebelum dibongkar.
  String? _tokenFrom(Object? payload) {
    if (payload is! Map) return null;
    final token = payload['token'];
    if (token is String && token.isNotEmpty) return token;
    final data = payload['data'];
    if (data is Map) {
      final nested = data['token'];
      if (nested is String && nested.isNotEmpty) return nested;
    }
    return null;
  }

  Map<String, Object?> _data(Object? payload) {
    if (payload is Map) {
      final data = payload['data'];
      if (data is Map) return Map<String, Object?>.from(data);
      return Map<String, Object?>.from(payload);
    }
    return <String, Object?>{};
  }

  String _hex(int value) =>
      '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  String _status(ItemStatus status) => switch (status) {
    ItemStatus.ready => 'ready',
    ItemStatus.needsWash => 'needs_wash',
    ItemStatus.inLaundry => 'in_laundry',
  };
}
