import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ProfileCleanup {
  /// Menghapus seluruh cache lokal & foto privat (R-1.6).
  Future<void> clearAll();
}

class LocalProfileCleanup implements ProfileCleanup {
  @override
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      final documents = await getApplicationDocumentsDirectory();
      final photos = Directory(
        '${documents.path}${Platform.pathSeparator}closet_photos',
      );
      if (await photos.exists()) await photos.delete(recursive: true);
    } catch (error) {
      debugPrint('Gagal membersihkan data akun: $error');
    }
  }
}
