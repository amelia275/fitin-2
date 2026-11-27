import 'package:flutter/painting.dart';

/// Palet FitIn — nilai diambil langsung dari file Figma (35 layar).
/// Nama mengikuti peran, bukan warna, agar aman saat tema berubah.
abstract final class AppColors {
  // Latar
  static const page = Color(0xFFFFFFFF);
  static const surface1 = Color(0xFFF7F1EB);
  static const surface2 = Color(0xFFFBF8F4);
  static const surface3 = Color(0xFFF1EEEB);
  static const surface4 = Color(0xFFEEE7DF);

  // Teks
  static const ink1 = Color(0xFF211C29);
  static const ink2 = Color(0xFF49352B);
  static const ink3 = Color(0xFF3F2B20);
  static const ink4 = Color(0xFF503A30);

  // Teks pendukung
  static const support1 = Color(0xFF7C6859);
  static const support2 = Color(0xFF6C5747);

  // Label kecil
  static const label1 = Color(0xFF6E635E);
  static const label2 = Color(0xFF655044);
  static const label3 = Color(0xFF8A7361);
  static const label4 = Color(0xFF9C8C7C);

  // Aksen
  static const accent1 = Color(0xFF6B4933);
  static const accent2 = Color(0xFF73533E);
  static const accent3 = Color(0xFFD1AA86);
  static const accent4 = Color(0xFFEFE0D2);
  static const accent5 = Color(0xFFE8D6C7);
  static const accent6 = Color(0xFFB79C86);
  static const accent7 = Color(0xFFB0795A);

  // Garis
  static const border1 = Color(0xFFE4D6C9);
  static const border2 = Color(0xFFDED3CA);
  static const border3 = Color(0xFFD9CEC4);
  static const border4 = Color(0xFFE8DDD3);
  static const border5 = Color(0xFFEFE6DE);
  static const border6 = Color(0xFFC39F7E);

  // Status
  static const destructive = Color(0xFF9E4A36);
  static const ready = Color(0xFF6F8A6A);

  // Status pill closet (Figma 02): teks di atas pill berwarna
  static const onAccent = Color(0xFFFFF9F2);
  static const washInk = Color(0xFF4F3322);
  static const laundryInk = Color(0xFF79563F);

  // Permukaan & garis khusus Closet
  static const fieldFill = Color(0xFFF8F4EF);
  static const hairline = Color(0xFFEEE6DE);

  // Overlay
  static const scrim = Color(0xFF2B1F18);
  static const scrim38 = Color(0x612B1F18);
  static const white = Color(0xFFFFFFFF);

  /// Kapas untuk nav bar kaca.
  static const glass = Color(0xB8FFFFFF);

  // ── Token visual baru (tambahan, tidak mengganti token Figma) ──────────

  /// Gradasi hangat untuk kartu ringkasan & hero copy.
  static const warmStart = Color(0xFFFBF3E9);
  static const warmEnd = Color(0xFFF4E7D7);

  /// Gradasi lembut untuk kartu \"siap pakai\".
  static const freshStart = Color(0xFFF3F0E6);
  static const freshEnd = Color(0xFFEDE7D7);

  /// Warna status yang lebih berani tapi tetap senada.
  static const readyDeep = Color(0xFF4F7157);
  static const readySoft = Color(0xFFE4EFE3);
  static const washDeep = Color(0xFFB4763E);
  static const washSoft = Color(0xFFFAEBD8);
  static const laundryDeep = Color(0xFF7C6A97);
  static const laundrySoft = Color(0xFFECE7F3);

  /// Aksen verdict.
  static const worthItInk = Color(0xFF5C7A52);
  static const worthItSoft = Color(0xFFEAF1E6);
  static const skipInk = Color(0xFF9E4A36);
  static const skipSoft = Color(0xFFFBEFE9);

  /// Bayangan lembut supaya kartu tidak terasa flat.
  static const cardShadow = Color(0x142B1F18);
  static const cardShadowStrong = Color(0x242B1F18);
}
