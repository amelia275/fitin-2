/// Brief yang diketik user di 06 (PRD R-5.1–R-5.3).
library;

enum StylistMood { minimal, classic, street, romantic }

class StylistBrief {
  const StylistBrief({
    required this.place,
    required this.time,
    this.mood = StylistMood.minimal,
    this.note = '',
    this.reuse = false,
  });

  /// `campus`, `Office`, `Evening`, `Ceremony`, atau teks bebas.
  final String place;
  final String time;
  final StylistMood mood;
  final String note;
  final bool reuse;

  /// Turunan dari quick brief; dipakai sebagai chip di 06a.
  String get detail => '$place · $time';

  StylistBrief copyWith({
    String? place,
    String? time,
    StylistMood? mood,
    String? note,
    bool? reuse,
  }) {
    return StylistBrief(
      place: place ?? this.place,
      time: time ?? this.time,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      reuse: reuse ?? this.reuse,
    );
  }
}
