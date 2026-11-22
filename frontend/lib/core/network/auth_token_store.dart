import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AuthTokenStore {
  Future<String?> load();
  Future<void> save(String token);
  Future<void> clear();
}

class SharedPreferencesAuthTokenStore implements AuthTokenStore {
  static const _key = 'auth.token';

  @override
  Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> save(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

class MemoryAuthTokenStore implements AuthTokenStore {
  String? _token;

  @override
  Future<String?> load() async => _token;

  @override
  Future<void> save(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
