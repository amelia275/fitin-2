import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:fitin_app/core/network/api_actions.dart';

/// Pendaftaran token FCM. Aman dipanggil walau Firebase belum dikonfigurasi:
/// seluruh kegagalan ditelan supaya login tidak terhalang notifikasi.
class PushNotificationService {
  const PushNotificationService(this._actions);

  final ApiActions _actions;

  Future<void> register() async {
    if (!_hasFirebaseConfig()) return;

    try {
      if (Firebase.apps.isEmpty) {
        if (kIsWeb) {
          await Firebase.initializeApp(options: _webOptions);
        } else {
          await Firebase.initializeApp();
        }
      }

      final permission = await FirebaseMessaging.instance.requestPermission();
      if (permission.authorizationStatus == AuthorizationStatus.denied) return;

      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;

      await _actions.registerDevice(platform: _platform, token: token);
    } catch (error) {
      debugPrint('FCM register dilewati: $error');
    }
  }

  FirebaseOptions get _webOptions => FirebaseOptions(
    apiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
    appId: const String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId: const String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    ),
    projectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
    authDomain: const String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
  );

  String get _platform {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    return 'ios';
  }

  bool _hasFirebaseConfig() {
    if (!kIsWeb) return true;
    return const String.fromEnvironment('FIREBASE_API_KEY').isNotEmpty;
  }
}
