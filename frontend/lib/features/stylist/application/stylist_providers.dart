import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';
import 'package:fitin_app/features/stylist/domain/stylist_engine.dart';
import 'package:fitin_app/features/stylist/domain/stylist_look.dart';

/// Sesi stylist berumur pendek: look terakhir dipakai ulang oleh tombol
/// `Reuse` di 06. Disimpan di memori, tidak perlu dipersisten.
class StylistSessionStore {
  StylistBrief? lastBrief;
  List<StylistLook> lastLooks = const [];
  DateTime? lastLoggedAt;
}

final stylistSessionStoreProvider = Provider<StylistSessionStore>(
  (ref) => StylistSessionStore(),
);

final stylistEngineProvider = Provider<StylistEngine>(
  (ref) => const StylistEngine(),
);

/// "Cuaca" sementara sampai server mem-proxy Open-Meteo (PRD §8.6).
final stylistWeatherProvider = Provider<String>((ref) => '28°C humid');

final stylistWeatherBadgeProvider = Provider<String>((ref) => '28°C · Humid');
