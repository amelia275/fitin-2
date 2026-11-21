import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitin_app/features/auth/domain/auth_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession?> load();
  Future<void> save(AuthSession session);
}

class LocalAuthRepository implements AuthRepository {
  static const _key = 'auth.session';

  @override
  Future<AuthSession?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return AuthSession.fromJson(decoded);
    } catch (error) {
      debugPrint('Sesi lokal tidak bisa dibaca: $error');
      return null;
    }
  }

  @override
  Future<void> save(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(session.toJson()));
  }
}

class MemoryAuthRepository implements AuthRepository {
  MemoryAuthRepository([this._session]);

  AuthSession? _session;

  @override
  Future<AuthSession?> load() async => _session;

  @override
  Future<void> save(AuthSession session) async => _session = session;
}
