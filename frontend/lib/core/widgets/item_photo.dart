import 'dart:io';

import 'package:flutter/material.dart';

import 'package:fitin_app/app/theme/app_colors.dart';

/// Foto item: bisa aset bawaan (data demo) atau file hasil kamera di
/// perangkat. Dipusatkan di sini supaya semua layar otomatis mendukung
/// foto asli begitu alur kamera aktif.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.excludeFromSemantics = true,
  });

  final String source;
  final BoxFit fit;
  final int? cacheWidth;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return const _PhotoFallback();

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        cacheWidth: cacheWidth,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: _photoFallback,
      );
    }

    // Signed URL dari API (foto privat).
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return Image.network(
        source,
        fit: fit,
        cacheWidth: cacheWidth,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: _photoFallback,
      );
    }

    return Image.file(
      File(source),
      fit: fit,
      cacheWidth: cacheWidth,
      excludeFromSemantics: excludeFromSemantics,
      errorBuilder: _photoFallback,
    );
  }
}

Widget _photoFallback(BuildContext context, Object error, StackTrace? stack) =>
    const _PhotoFallback();

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surface3,
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 24,
          color: AppColors.label4,
        ),
      ),
    );
  }
}
