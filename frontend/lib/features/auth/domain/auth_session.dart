/// Sesi masuk lokal.Placeholder sampai endpoint Sanctum / Google / Apple
/// tersedia (PRD D3, R-1.1, R-1.8–R-1.11).
library;

enum AuthProviderKind { email, google, apple }

class AuthSession {
  const AuthSession({
    this.signedIn = true,
    this.email = 'ayu.prameswari@gmail.com',
    this.name = 'Ayu Prameswari',
    this.provider = AuthProviderKind.email,
    this.onboardingDone = true,
  });

  final bool signedIn;
  final String email;
  final String name;
  final AuthProviderKind provider;
  final bool onboardingDone;

  Map<String, Object?> toJson() => {
    'signedIn': signedIn,
    'email': email,
    'name': name,
    'provider': provider.name,
    'onboardingDone': onboardingDone,
  };

  factory AuthSession.fromJson(Map<String, Object?> json) {
    var provider = AuthProviderKind.email;
    for (final value in AuthProviderKind.values) {
      if (value.name == json['provider']) provider = value;
    }

    return AuthSession(
      signedIn: json['signedIn'] as bool? ?? true,
      email: json['email'] as String? ?? 'ayu.prameswari@gmail.com',
      name: json['name'] as String? ?? 'Ayu Prameswari',
      provider: provider,
      onboardingDone: json['onboardingDone'] as bool? ?? true,
    );
  }

  AuthSession copyWith({
    bool? signedIn,
    String? email,
    String? name,
    AuthProviderKind? provider,
    bool? onboardingDone,
  }) {
    return AuthSession(
      signedIn: signedIn ?? this.signedIn,
      email: email ?? this.email,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}
