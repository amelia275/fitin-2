import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

enum PhotoSource { camera, gallery }

/// Mengambil foto dari kamera/galeri lalu **menyalinnya ke folder dokumen
/// aplikasi**, supaya path-nya tetap valid setelah app ditutup (foto pribadi
/// tidak boleh bergantung pada cache sementara).
class PhotoPicker {
  PhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// `null` = user membatalkan, atau sumber tidak tersedia di perangkat.
  Future<String?> pick(PhotoSource source) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1800,
        imageQuality: 88,
      );
    } catch (error) {
      debugPrint('Foto tidak bisa diambil ($source): $error');
      return null;
    }

    if (file == null) return null;
    return _persist(File(file.path));
  }

  Future<String> _persist(File source) async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory(
      '${documents.path}${Platform.pathSeparator}closet_photos',
    );
    if (!await folder.exists()) await folder.create(recursive: true);

    final extension = source.path.contains('.')
        ? source.path.substring(source.path.lastIndexOf('.'))
        : '.jpg';
    final name = 'item_${DateTime.now().microsecondsSinceEpoch}$extension';
    final target = File('${folder.path}${Platform.pathSeparator}$name');
    await source.copy(target.path);
    return target.path;
  }
}

/// Di test/pratinjau diganti fake supaya tidak membuka kamera.
final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());
