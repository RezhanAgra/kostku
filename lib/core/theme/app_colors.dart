import 'package:material_ui/material_ui.dart';

/// Samakan nilai ini dengan Variables di Figma (halaman 01 Foundations).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B6EF3);
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1C2333);
  static const Color textSecondary = Color(0xFF6B7385);

  // Warna status (badge).
  static const Color success = Color(0xFF1E9E5A); // lunas, tersedia
  static const Color warning = Color(0xFFE0A100); // sebagian, diproses
  static const Color danger = Color(0xFFD64545); // telat
  static const Color info = Color(0xFF1B6EF3); // terisi
  static const Color neutral = Color(0xFF8A90A0); // batal, perbaikan
}
