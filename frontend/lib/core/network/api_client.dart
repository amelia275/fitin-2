import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:fitin_app/core/network/api_exception.dart';
import 'package:fitin_app/core/network/auth_token_store.dart';
import 'package:fitin_app/core/services/offline_cache.dart';

/// Client HTTP minimal untuk API FitIn. Token disimpan terpisah supaya bisa
/// dibersihkan saat sign out tanpa mengubah state provider lain.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokenStore,
    required this.cache,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final AuthTokenStore tokenStore;
  final OfflineCache cache;
  final http.Client _client;
  String? _token;

  Future<void> loadToken() async => _token = await tokenStore.load();

  Future<void> setToken(String? token) async {
    _token = token;
    if (token == null) {
      await tokenStore.clear();
    } else {
      await tokenStore.save(token);
    }
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;

  Future<Object?> get(String path) => _request('GET', path);

  Future<Object?> post(String path, [Object? body]) =>
      _request('POST', path, body: body);

  Future<Object?> patch(String path, [Object? body]) =>
      _request('PATCH', path, body: body);

  Future<Object?> delete(String path) => _request('DELETE', path);

  Future<Object?> upload(String path, String field, String filePath) async {
    await _ensureToken();
    final uri = _uri(path);
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_headers(includeContentType: false))
      ..files.add(await http.MultipartFile.fromPath(field, filePath));
    final streamed = await _client.send(request);
    return _decode(await http.Response.fromStream(streamed));
  }

  Future<void> _ensureToken() async {
    _token ??= await tokenStore.load();
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({bool includeContentType = true}) => {
    'Accept': 'application/json',
    if (includeContentType) 'Content-Type': 'application/json',
    if (hasToken) 'Authorization': 'Bearer $_token',
  };

  Future<Object?> _request(String method, String path, {Object? body}) async {
    await _ensureToken();
    final request = http.Request(method, _uri(path))
      ..headers.addAll(_headers())
      ..body = body == null ? '' : jsonEncode(body);
    final streamed = await _client.send(request);
    return _decode(await http.Response.fromStream(streamed));
  }

  Object? _decode(http.Response response) {
    final text = response.body;
    Object? decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } catch (_) {
        decoded = null;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final message = decoded is Map && decoded['message'] is String
        ? decoded['message'] as String
        : 'Request gagal (${response.statusCode})';
    throw ApiException(message, statusCode: response.statusCode);
  }
}
