import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:fitin_app/core/network/api_actions.dart';
import 'package:fitin_app/core/network/api_client.dart';
import 'package:fitin_app/core/network/api_repositories.dart';
import 'package:fitin_app/core/network/auth_token_store.dart';
import 'package:fitin_app/core/services/offline_cache.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';

const _base = 'http://127.0.0.1:8000/api/v1';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: const {'content-type': 'application/json'},
);

ApiClient _client(AuthTokenStore store, http.Client mock) => ApiClient(
  baseUrl: _base,
  tokenStore: store,
  cache: const OfflineCache(),
  client: mock,
);

void main() {
  test('login menyimpan token yang dikirim di root respons', () async {
    final store = MemoryAuthTokenStore();
    final client = _client(
      store,
      MockClient((request) async {
        expect(request.url.path, endsWith('/auth/login'));
        return _json({
          'data': {'id': 1, 'name': 'Ayu', 'email': 'ayu@example.com'},
          'token': 'token-login',
        });
      }),
    );

    final data = await ApiActions(client)
        .login(email: 'ayu@example.com', password: 'password123');

    expect(data['name'], 'Ayu');
    expect(await store.load(), 'token-login');
    expect(client.hasToken, isTrue);
  });

  test('register menyimpan token yang dikirim di root respons', () async {
    final store = MemoryAuthTokenStore();
    final client = _client(
      store,
      MockClient((request) async {
        expect(request.url.path, endsWith('/auth/register'));
        return _json({
          'data': {'id': 2, 'name': 'Amelia', 'email': 'amelia@example.com'},
          'token': 'token-register',
        }, 201);
      }),
    );

    await ApiActions(client).register(
      name: 'Amelia',
      email: 'amelia@example.com',
      password: 'password123',
    );

    expect(await store.load(), 'token-register');
    expect(client.hasToken, isTrue);
  });

  test('token tersimpan dibaca ulang saat aplikasi start', () async {
    final store = MemoryAuthTokenStore();
    await store.save('token-dari-storage');
    final authHeaders = <String?>[];

    final client = _client(
      store,
      MockClient((request) async {
        authHeaders.add(request.headers['Authorization']);
        if (request.url.path.endsWith('/auth/me')) {
          return _json({
            'data': {'email': 'ayu@example.com', 'name': 'Ayu'},
          });
        }
        return _json({'data': {}});
      }),
    );

    // Client baru belum punya token di memory, sama seperti saat start.
    expect(client.hasToken, isFalse);

    final session = await ApiAuthRepository(client).load();

    expect(session?.signedIn, isTrue);
    expect(session?.email, 'ayu@example.com');
    expect(authHeaders.first, 'Bearer token-dari-storage');

    // Request berikutnya tetap memakai token yang sudah dimuat.
    await client.get('/home');
    expect(authHeaders.last, 'Bearer token-dari-storage');
  });

  test('foto hasil kamera ikut di-upload setelah item dibuat', () async {
    final paths = <String>[];
    final client = _client(
      MemoryAuthTokenStore(),
      MockClient((request) async {
        paths.add(request.url.path);
        if (request.url.path == '/api/v1/closet') {
          return _json({
            'data': {'id': 99},
          });
        }
        return _json({
          'data': {'id': 99, 'photo_url': 'http://x'},
        }, 201);
      }),
    );

    await ApiActions(client).addItem(
      ClosetItem(
        id: 'local-1',
        name: 'Shirt',
        category: ClosetCategory.tops,
        colorName: 'Ivory',
        colorHex: 0xFFEFE6DA,
        asset: 'C:/Users/LENOVO/fitin/frontend/assets/images/item_ivory_blouse.png',
        status: ItemStatus.ready,
        price: 100000,
        addedAt: DateTime(2026, 12, 8),
      ),
    );

    expect(paths, ['/api/v1/closet', '/api/v1/closet/99/photos']);
  });
}
