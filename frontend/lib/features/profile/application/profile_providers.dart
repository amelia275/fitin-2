import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/profile/data/profile_cleanup.dart';
import 'package:fitin_app/features/profile/data/profile_repository.dart';
import 'package:fitin_app/features/profile/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(),
);

final profileCleanupProvider = Provider<ProfileCleanup>(
  (ref) => LocalProfileCleanup(),
);

class ProfileNotifier extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    final stored = await ref.watch(profileRepositoryProvider).load();
    return stored ?? UserProfile(joinedAt: DateTime(2025, 3, 1));
  }

  UserProfile get _profile =>
      state.value ?? UserProfile(joinedAt: DateTime(2025, 3, 1));

  void setProfile(UserProfile profile) => _commit(profile);

  void updateNotifications(bool enabled) =>
      _commit(_profile.copyWith(notifications: enabled));

  void updateSize(ProfileSize size) => _commit(_profile.copyWith(size: size));

  void _commit(UserProfile next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  Future<void> _save(UserProfile profile) async {
    try {
      await ref.read(profileRepositoryProvider).save(profile);
    } catch (error) {
      debugPrint('Gagal menyimpan profil: $error');
    }
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
