import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/utils/colour_palette.dart';

/// Warna yang dibaca dari foto. `name` mengikuti palet 32 nama, `colour`
/// adalah rata-rata piksel di tengah foto.
class DetectedColour {
  const DetectedColour({required this.name, required this.colour});

  final String name;
  final Color colour;
}

/// Deteksi warna lokal (placeholder untuk PRD D6 yang nanti dihitung di
/// server). Rata-rata piksel bagian tengah foto lalu dipetakan ke nama palet
/// terdekat di ruang Lab.
class ColourDetector {
  Future<DetectedColour?> detect(String source) async {
    try {
      final bytes = await _readBytes(source);
      if (bytes == null) return null;

      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 72);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final width = image.width;
      final height = image.height;
      image.dispose();
      if (data == null) return null;

      final pixels = data.buffer.asUint8List();
      var red = 0;
      var green = 0;
      var blue = 0;
      var samples = 0;

      // Hanya area tengah (25%–75%) supaya latar foto tidak mendominasi.
      final left = (width * 0.25).round();
      final right = (width * 0.75).round();
      final top = (height * 0.25).round();
      final bottom = (height * 0.75).round();

      for (var y = top; y < bottom; y++) {
        for (var x = left; x < right; x++) {
          final index = (y * width + x) * 4;
          if (index + 3 >= pixels.length) continue;
          if (pixels[index + 3] < 200) continue;
          red += pixels[index];
          green += pixels[index + 1];
          blue += pixels[index + 2];
          samples++;
        }
      }

      if (samples == 0) return null;

      final colour = Color.fromARGB(
        255,
        (red / samples).round().clamp(0, 255),
        (green / samples).round().clamp(0, 255),
        (blue / samples).round().clamp(0, 255),
      );
      return DetectedColour(name: nearestColour(colour).name, colour: colour);
    } catch (error) {
      debugPrint('Deteksi warna gagal: $error');
      return null;
    }
  }

  Future<Uint8List?> _readBytes(String source) async {
    if (source.startsWith('assets/')) {
      final data = await rootBundle.load(source);
      return data.buffer.asUint8List();
    }
    final file = File(source);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }
}

/// Diganti fake di widget test supaya tidak mendekode gambar sungguhan.
final colourDetectorProvider = Provider<ColourDetector>(
  (ref) => ColourDetector(),
);
