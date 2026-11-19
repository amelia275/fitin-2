import 'package:flutter/painting.dart';

/// Skala tipe **produksi** (PRD §5.2, keputusan D2).
/// Figma memakai ukuran lebih kecil (body 11, card detail 10.5);
/// angka di sini adalah spesifikasi implementasi, bukan hasil 1:1.
abstract final class AppType {
  static const family = 'PlusJakartaSans';

  /// Judul layar · Figma 24/30 SemiBold ls −0.5
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w600,
  );

  /// Judul hero · Figma 19/24 → produksi 22/28
  static const heroTitle = TextStyle(
    fontFamily: family,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
  );

  /// Judul seksi di dalam layar · Figma 16/22
  static const sectionTitle = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 23 / 17,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
  );

  /// Judul kartu · Figma 12.5/17 → 14/20
  static const cardTitle = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );

  /// Body · Figma 11/16 → 13/19
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 19 / 13,
    fontWeight: FontWeight.w400,
  );

  /// Body pendukung · Figma 12/18 → 13/19
  static const support = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 19 / 13,
    fontWeight: FontWeight.w400,
  );

  /// Detail kartu · Figma 10.5/15 → 12/17
  static const cardDetail = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
  );

  /// Label seksi kapital · Figma 10/15 ls 0.7 → 11/16
  static const sectionLabel = TextStyle(
    fontFamily: family,
    fontSize: 11,
    height: 16 / 11,
    letterSpacing: 0.7,
    fontWeight: FontWeight.w500,
  );

  /// Chip / filter · Figma 11/16 → 12/17
  static const chip = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Badge status · Figma 9/12 ls 0.5 → 10/13
  static const badge = TextStyle(
    fontFamily: family,
    fontSize: 10,
    height: 13 / 10,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w600,
  );

  /// CTA · Figma 13/18 → 15/20
  static const cta = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  /// Angka besar (statistik) — mengikuti title, dipakai di detail item & insights.
  static const statValue = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.3,
    fontWeight: FontWeight.w600,
  );
}
