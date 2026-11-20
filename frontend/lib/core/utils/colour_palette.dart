import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Palet warna yang dipakai untuk memberi nama warna hasil deteksi
/// (PRD D6: deteksi di server, palet ±24 nama). Versi Dart ini menjadi
/// placeholder sampai endpoint deteksi tersedia, dan dipakai juga oleh
/// sheet "Adjust colour".
class ColourEntry {
  const ColourEntry(this.name, this.hex);

  final String name;

  /// ARGB, mis. `0xFFEFE6DA`.
  final int hex;

  Color get color => Color(hex);
}

const colourPalette = <ColourEntry>[
  ColourEntry('Ivory', 0xFFEFE6DA),
  ColourEntry('Cream', 0xFFF2E8D5),
  ColourEntry('White', 0xFFF7F5F2),
  ColourEntry('Sand', 0xFFE3D3BC),
  ColourEntry('Beige', 0xFFD6C3A8),
  ColourEntry('Tan', 0xFFC9A87C),
  ColourEntry('Camel', 0xFFB98C63),
  ColourEntry('Khaki', 0xFFB7A77B),
  ColourEntry('Olive', 0xFF7C7A55),
  ColourEntry('Sage', 0xFFA8B49A),
  ColourEntry('Green', 0xFF5F7A5A),
  ColourEntry('Teal', 0xFF3F6F6B),
  ColourEntry('Sky blue', 0xFF9DBAD3),
  ColourEntry('Blue', 0xFF4A6FA5),
  ColourEntry('Navy', 0xFF4A5468),
  ColourEntry('Indigo', 0xFF5A6B85),
  ColourEntry('Lilac', 0xFFB6A6C8),
  ColourEntry('Purple', 0xFF7A5C8E),
  ColourEntry('Pink', 0xFFE7C3BC),
  ColourEntry('Blush', 0xFFEFD3CC),
  ColourEntry('Rose', 0xFFC98F86),
  ColourEntry('Red', 0xFFA83A32),
  ColourEntry('Burgundy', 0xFF6E2B32),
  ColourEntry('Terracotta', 0xFFB4694E),
  ColourEntry('Rust', 0xFF9E4A36),
  ColourEntry('Mustard', 0xFFC9A227),
  ColourEntry('Yellow', 0xFFE3C766),
  ColourEntry('Brown', 0xFF6B4A36),
  ColourEntry('Chocolate', 0xFF4E3428),
  ColourEntry('Grey', 0xFF9A9A96),
  ColourEntry('Charcoal', 0xFF3A3A3A),
  ColourEntry('Black', 0xFF211C29),
];

/// Nama palet terdekat di ruang Lab (persepsi manusia), bukan RGB mentah.
ColourEntry nearestColour(Color colour) {
  final target = _lab(colour);
  var best = colourPalette.first;
  var bestDistance = double.infinity;

  for (final entry in colourPalette) {
    final lab = _lab(entry.color);
    final dl = target[0] - lab[0];
    final da = target[1] - lab[1];
    final db = target[2] - lab[2];
    final distance = dl * dl + da * da + db * db;
    if (distance < bestDistance) {
      bestDistance = distance;
      best = entry;
    }
  }
  return best;
}

/// Kesan warna untuk baris "Read from your photo · warm neutral".
enum ColourTone { warmNeutral, coolNeutral, neutral, warm, cool }

ColourTone colourTone(Color colour) {
  final hsl = HSLColor.fromColor(colour);
  final hue = hsl.hue;
  final warm = hue < 90 || hue >= 330;
  final cool = hue >= 150 && hue < 300;

  // Warna sangat pucat (Ivory, Cream, White) tetap dibaca sebagai netral
  // meskipun saturasi HSL-nya tidak nol — sesuai copy Figma "warm neutral".
  final pale = hsl.lightness > 0.85 && hsl.saturation < 0.45;

  if (hsl.saturation < 0.14 || pale) {
    if (warm) return ColourTone.warmNeutral;
    if (cool) return ColourTone.coolNeutral;
    return ColourTone.neutral;
  }
  if (warm) return ColourTone.warm;
  if (cool) return ColourTone.cool;
  return ColourTone.neutral;
}

/// `#EFE6DA` untuk ditampilkan di sheet adjust colour.
String colourHex(Color colour) {
  String channel(double value) =>
      (value * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${channel(colour.r)}${channel(colour.g)}${channel(colour.b)}'
      .toUpperCase();
}

double _linear(double channel) => channel <= 0.04045
    ? channel / 12.92
    : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

double _pivot(double value) => value > 0.008856
    ? math.pow(value, 1 / 3).toDouble()
    : 7.787 * value + 16 / 116;

List<double> _lab(Color colour) {
  final r = _linear(colour.r);
  final g = _linear(colour.g);
  final b = _linear(colour.b);

  final x = (r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.95047;
  final y = r * 0.2126 + g * 0.7152 + b * 0.0722;
  final z = (r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.08883;

  final fx = _pivot(x);
  final fy = _pivot(y);
  final fz = _pivot(z);

  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}
