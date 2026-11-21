import 'package:flutter/painting.dart';

import 'package:fitin_app/core/utils/colour_palette.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/stylist/domain/stylist_brief.dart';
import 'package:fitin_app/features/stylist/domain/stylist_look.dart';

/// Engine deterministik untuk 4 look (PRD §8.4).
///
/// Belum memakai LLM: skor dihitung dari bobot cuaca/formalitas/harmoni/
/// kebaruan/kelengkapan supaya bisa diuji. Nanti bisa diganti endpoint server.
class StylistEngine {
  const StylistEngine();

  static const lookCount = 4;

  List<StylistLook> compose({
    required List<ClosetItem> items,
    required StylistBrief brief,
    required String weather,
    required DateTime now,
  }) {
    final ready = [
      for (final item in items)
        if (item.status == ItemStatus.ready) item,
    ];
    if (ready.isEmpty) return const [];

    final groups = <ClosetCategory, List<ClosetItem>>{
      for (final category in ClosetCategory.values)
        category: [
          for (final item in ready)
            if (item.category == category) item,
        ],
    };
    final fallback = <ClosetItem>[
      for (final category in ClosetCategory.values) ...groups[category]!,
    ];

    final looks = <StylistLook>[];
    for (var index = 0; index < lookCount; index++) {
      // Flat-lay Figma memakai 4 potong: atasan, bawahan, sepatu, tas.
      final categories = [
        ClosetCategory.tops,
        ClosetCategory.bottoms,
        ClosetCategory.shoes,
        ClosetCategory.bags,
      ];
      final selected = <ClosetItem>[];
      for (final category in categories) {
        var candidates = groups[category]!;
        if (candidates.isEmpty && category == ClosetCategory.bags) {
          candidates = groups[ClosetCategory.outerwear]!;
        }
        if (candidates.isEmpty) continue;
        selected.add(candidates[index % candidates.length]);
      }
      // Bila salah satu kategori kosong, lengkapi dari item ready lain.
      if (selected.length < 4 && fallback.length > selected.length) {
        for (final item in fallback) {
          if (selected.length >= 4) break;
          if (!selected.contains(item)) selected.add(item);
        }
      }
      if (selected.isEmpty) continue;

      final score = _score(selected, brief, now);
      final neutral = selected.any(
        (item) => const {
          'Ivory',
          'Cream',
          'White',
          'Sand',
          'Beige',
          'Tan',
        }.contains(item.colorName),
      );
      final paletteLabel = neutral
          ? 'beige'
          : selected.first.colorName.toLowerCase();
      final shoes = selected.firstWhere(
        (item) => item.category == ClosetCategory.shoes,
        orElse: () => selected.last,
      );

      looks.add(
        StylistLook(
          index: index + 1,
          title: _title(brief.mood, paletteLabel, index),
          context: '${brief.place} · ${brief.time} · $weather',
          score: score,
          items: List.unmodifiable(selected),
          reasons: [
            StylistReason(kind: StylistReasonKind.breathable, value: weather),
            StylistReason(
              kind: StylistReasonKind.palette,
              value: _paletteNames(selected),
            ),
            StylistReason(
              kind: StylistReasonKind.occasion,
              value: '${shoes.name}|${brief.place.toLowerCase()}',
            ),
          ],
        ),
      );
    }
    return looks;
  }

  String _title(StylistMood mood, String palette, int index) {
    final suffix = index == 0 ? palette : '$palette ${index + 1}';
    return switch (mood) {
      StylistMood.minimal => 'Light layers, tonal $suffix',
      StylistMood.classic => 'Classic lines, $suffix palette',
      StylistMood.street => 'Easy street, $suffix tones',
      StylistMood.romantic => 'Soft layers, $suffix hues',
    };
  }

  String _paletteNames(List<ClosetItem> items) {
    final names = <String>[];
    for (final item in items) {
      if (!names.contains(item.colorName)) names.add(item.colorName);
      if (names.length == 3) break;
    }
    return names.join(', ');
  }

  int _score(List<ClosetItem> items, StylistBrief brief, DateTime now) {
    final hasTop = items.any((item) => item.category == ClosetCategory.tops);
    final weather = hasTop ? 0.95 : 0.8;

    final place = brief.place.toLowerCase();
    final formality = place.contains('ceremony')
        ? 0.82
        : place.contains('office') || place.contains('internship')
        ? 0.88
        : place.contains('dinner') || place.contains('evening')
        ? 0.9
        : 0.95;

    final tones = {for (final item in items) colourTone(Color(item.colorHex))}
        .length;
    final harmony = (1 - (tones - 1) * 0.1).clamp(0.0, 1.0);

    final ages = [
      for (final item in items)
        item.lastWorn == null ? 30 : now.difference(item.lastWorn!).inDays,
    ];
    final averageAge = ages.isEmpty
        ? 0
        : ages.reduce((a, b) => a + b) / ages.length;
    final novelty = (averageAge / 3).clamp(0.0, 1.0);

    final categories = {for (final item in items) item.category}.length;
    final completeness = categories / 4;

    final total =
        0.30 * weather +
        0.25 * formality +
        0.20 * harmony +
        0.15 * novelty +
        0.10 * completeness;
    return (total * 100).round().clamp(0, 100);
  }
}
