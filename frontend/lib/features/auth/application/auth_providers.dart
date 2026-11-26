import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/network/api_repositories.dart';
import 'package:fitin_app/features/auth/data/auth_repository.dart';
import 'package:fitin_app/features/auth/domain/auth_session.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiConfig.isRemote
      ? ApiAuthRepository(ref.watch(apiClientProvider))
      : LocalAuthRepository(),
);

class AuthNotifier extends AsyncNotifier<AuthSession> {
  @override
  Future<AuthSession> build() async {
    final stored = await ref.watch(authRepositoryProvider).load();
    if (stored != null) return stored;

    // Mode lokal: demo langsung masuk. Mode API: tanpa token → ke /auth.
    return AuthSession(signedIn: !ApiConfig.isRemote, onboardingDone: true);
  }

  AuthSession get _session => state.value ?? const AuthSession();

  Future<void> signIn({
    required String email,
    required String name,
    AuthProviderKind provider = AuthProviderKind.email,
    String? password,
  }) async {
    var resolvedName = name;
    if (ApiConfig.isRemote && provider == AuthProviderKind.email) {
      final data = await ref
          .read(apiActionsProvider)
          .login(email: email, password: password ?? '');
      resolvedName = (data['name'] as String?) ?? name;
    }

    _commit(
      _session.copyWith(
        signedIn: true,
        email: email,
        name: resolvedName,
        provider: provider,
      ),
    );
    unawaited(ref.read(pushNotificationServiceProvider).register());
  }

  /// Dipanggil setelah callback OAuth sosial menyimpan token.
  Future<void> completeSocialLogin(String token) async {
    await ref.read(apiClientProvider).setToken(token);
    state = AsyncData(
      await ref.read(authRepositoryProvider).load() ??
          const AuthSession(signedIn: false, onboardingDone: true),
    );
    unawaited(ref.read(pushNotificationServiceProvider).register());
  }

  void signOut() {
    if (ApiConfig.isRemote) {
      unawaited(ref.read(apiActionsProvider).signOut());
    }
    _commit(_session.copyWith(signedIn: false));
  }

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
