import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fitin_app/features/profile/domain/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> load();
  Future<void> save(UserProfile profile);
}

class LocalProfileRepository implements ProfileRepository {
  static const _key = 'profile.user';

  @override
  Future<UserProfile?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return UserProfile.fromJson(decoded);
    } catch (error) {
      debugPrint('Profil lokal tidak bisa dibaca: $error');
      return null;
    }
  }

  @override
  Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
  }
}

class MemoryProfileRepository implements ProfileRepository {
  MemoryProfileRepository([this._profile]);

  UserProfile? _profile;

  @override
  Future<UserProfile?> load() async => _profile;

  @override
  Future<void> save(UserProfile profile) async => _profile = profile;
}
