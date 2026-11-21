/// Preferensi akun yang disimpan lokal (server menyusul bersama auth).
library;

enum ProfileSize { s, m, l, xl }

class UserProfile {
  const UserProfile({
    this.name = 'Ayu Prameswari',
    this.email = 'ayu.prameswari@gmail.com',
    required this.joinedAt,
    this.notifications = true,
    this.size = ProfileSize.m,
    this.hasPassword = true,
  });

  final String name;
  final String email;
  final DateTime joinedAt;
  final bool notifications;
  final ProfileSize size;

  /// Kata sandi tidak pernah disimpan di perangkat; hanya penanda bahwa akun
  /// memakai password (bukan sosial).
  final bool hasPassword;

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    'joinedAt': joinedAt.toIso8601String(),
    'notifications': notifications,
    'size': size.name,
    'hasPassword': hasPassword,
  };

  factory UserProfile.fromJson(Map<String, Object?> json) {
    final rawSize = json['size'];
    ProfileSize size = ProfileSize.m;
    for (final value in ProfileSize.values) {
      if (value.name == rawSize) size = value;
    }

    return UserProfile(
      name: json['name'] as String? ?? 'Ayu Prameswari',
      email: json['email'] as String? ?? 'ayu.prameswari@gmail.com',
      joinedAt:
          DateTime.tryParse(json['joinedAt'] as String? ?? '') ??
          DateTime(2025, 3, 1),
      notifications: json['notifications'] as bool? ?? true,
      size: size,
      hasPassword: json['hasPassword'] as bool? ?? true,
    );
  }

  UserProfile copyWith({
    String? name,
    String? email,
    DateTime? joinedAt,
    bool? notifications,
    ProfileSize? size,
    bool? hasPassword,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      joinedAt: joinedAt ?? this.joinedAt,
      notifications: notifications ?? this.notifications,
      size: size ?? this.size,
      hasPassword: hasPassword ?? this.hasPassword,
    );
  }
}
