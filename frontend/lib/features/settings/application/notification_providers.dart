import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/settings/data/notification_preferences.dart';

final notificationPreferencesRepositoryProvider =
    Provider<NotificationPreferencesRepository>(
      (ref) => LocalNotificationPreferencesRepository(),
    );

class NotificationPreferencesNotifier
    extends AsyncNotifier<NotificationPreferences> {
  @override
  Future<NotificationPreferences> build() async {
    final stored = await ref
        .watch(notificationPreferencesRepositoryProvider)
        .load();
    return stored ?? const NotificationPreferences();
  }

  void setPreferences(NotificationPreferences next) {
    state = AsyncData(next);
    unawaited(_save(next));
  }

  Future<void> _save(NotificationPreferences next) async {
    try {
      await ref.read(notificationPreferencesRepositoryProvider).save(next);
    } catch (error) {
      debugPrint('Gagal menyimpan preferensi: $error');
    }
  }
}

final notificationPreferencesProvider =
    AsyncNotifierProvider<
      NotificationPreferencesNotifier,
      NotificationPreferences
    >(NotificationPreferencesNotifier.new);

/// `true` saat mode offline sedang dipratinjau.
final isOfflineProvider = Provider<bool>((ref) {
  return ref.watch(notificationPreferencesProvider).value?.offlinePreview ??
      false;
});
