import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Memotong foto sesuai kotak crop yang dipilih di layar 11.
///
/// `crop` memakai koordinat ternormalisasi (0–1) terhadap area crop, dan
/// `areaAspect` adalah lebar/tinggi area tersebut (346/380 di Figma). Foto
/// ditampilkan dengan `BoxFit.cover`, jadi pemetaan yang sama dipakai di sini.
class PhotoCropper {
  Future<String> crop({
    required String source,
    required Rect crop,
    required double areaAspect,
  }) async {
    try {
      final bytes = await _readBytes(source);
      if (bytes == null) return source;

      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final imageWidth = image.width.toDouble();
      final imageHeight = image.height.toDouble();

      final areaWidth = areaAspect;
      const areaHeight = 1.0;
      final scale = math.max(areaWidth / imageWidth, areaHeight / imageHeight);
      final displayedWidth = imageWidth * scale;
      final displayedHeight = imageHeight * scale;
      final offsetX = (areaWidth - displayedWidth) / 2;
      final offsetY = (areaHeight - displayedHeight) / 2;

      double toSourceX(double value) =>
          ((value * areaWidth - offsetX) / scale).clamp(0.0, imageWidth);
      double toSourceY(double value) =>
          ((value * areaHeight - offsetY) / scale).clamp(0.0, imageHeight);

      final sourceRect = Rect.fromLTRB(
        toSourceX(crop.left),
        toSourceY(crop.top),
        toSourceX(crop.right),
        toSourceY(crop.bottom),
      );

      if (sourceRect.width < 8 || sourceRect.height < 8) return source;

      final outWidth = sourceRect.width.round();
      final outHeight = sourceRect.height.round();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        sourceRect,
        Rect.fromLTWH(0, 0, outWidth.toDouble(), outHeight.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final output = await picture.toImage(outWidth, outHeight);
      final data = await output.toByteData(format: ui.ImageByteFormat.png);

      image.dispose();
      output.dispose();
      picture.dispose();
      if (data == null) return source;

      final documents = await getApplicationDocumentsDirectory();
      final folder = Directory(
        '${documents.path}${Platform.pathSeparator}closet_photos',
      );
      if (!await folder.exists()) await folder.create(recursive: true);

      final name = 'crop_${DateTime.now().microsecondsSinceEpoch}.png';
      final target = File('${folder.path}${Platform.pathSeparator}$name');
      await target.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return target.path;
    } catch (error) {
      debugPrint('Crop foto gagal: $error');
      return source;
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

/// Diganti fake di widget test supaya tidak memproses gambar sungguhan.
final photoCropperProvider = Provider<PhotoCropper>((ref) => PhotoCropper());
