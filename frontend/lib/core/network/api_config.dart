/// Konfigurasi API.
///
/// Mode lokal dipakai bila `API_BASE_URL` tidak diberikan, sehingga seluruh
/// widget test tetap berjalan tanpa server. Jalankan dengan:
/// `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1`
library;

class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get isRemote => baseUrl.trim().isNotEmpty;

  static String get url => isRemote
      ? baseUrl.replaceAll(RegExp(r'/+$'), '')
      : 'http://127.0.0.1:8000/api/v1';
}
