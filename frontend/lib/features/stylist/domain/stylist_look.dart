import 'package:fitin_app/features/closet/domain/closet_item.dart';

/// Alasan yang ditampilkan di `WHY THIS WORKS` (07).
/// Teks akhir dirakit di UI supaya mengikuti locale aktif.
enum StylistReasonKind { breathable, palette, occasion }

class StylistReason {
  const StylistReason({
    required this.kind,
    required this.value,
    this.readyText,
  });

  final StylistReasonKind kind;
  final String value;

  /// Teks siap tampil dari server. Bila ada, UI memakainya apa adanya dan
  /// tidak merakit ulang dari template ARB (menghindari pengulangan copy).
  final String? readyText;
}

/// Satu look hasil compositing (PRD R-5.5 & §8.4).
class StylistLook {
  const StylistLook({
    required this.index,
    required this.title,
    required this.context,
    required this.score,
    required this.items,
    required this.reasons,
    this.remoteId,
  });

  /// 1-based, mengikuti copy `LOOK 01 OF 3`.
  final int index;
  final String title;
  final String context;
  final int score;
  final List<ClosetItem> items;
  final List<StylistReason> reasons;

  /// ID baris `looks` di server bila look berasal dari API.
  final int? remoteId;
}
