import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(),
);

class AuthNotifier extends AsyncNotifier<AuthSession> {
  @override
  Future<AuthSession> build() async {
    final stored = await ref.watch(authRepositoryProvider).load();
    // Demo dimulai dalam keadaan masuk & onboarding selesai supaya 35 layar
    // bisa dibuka langsung. Sign out akan mengubah flag ini.
    return stored ?? const AuthSession();
  }

  AuthSession get _session => state.value ?? const AuthSession();

  void signIn({
    required String email,
    required String name,
    AuthProviderKind provider = AuthProviderKind.email,
  }) {
    _commit(
      _session.copyWith(
        signedIn: true,
        email: email,
        name: name,
        provider: provider,
      ),
    );
  }

  void signOut() => _commit(_session.copyWith(signedIn: false));

  void finishOnboarding() => _commit(_session.copyWith(onboardingDone: true));

  void _commit(AuthSession next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  Future<void> _save(AuthSession session) async {
    try {
      await ref.read(authRepositoryProvider).save(session);
    } catch (error) {
      debugPrint('Gagal menyimpan sesi: $error');
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthSession>(
  AuthNotifier.new,
);
