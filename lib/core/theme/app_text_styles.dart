import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Tipografi aplikasi Peduli Lingkungan.
/// Judul menggunakan GoogleFonts.newsreader.
/// Teks isi & kontrol menggunakan GoogleFonts.sourceSans3 (ukuran teks isi minimal 16).
abstract final class AppTextStyles {
  // === JUDUL (Newsreader) ===
  static TextStyle get headlineLarge => GoogleFonts.newsreader(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.forest,
        height: 1.2,
      );

  static TextStyle get headlineMedium => GoogleFonts.newsreader(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
        height: 1.25,
      );

  static TextStyle get headlineSmall => GoogleFonts.newsreader(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
        height: 1.3,
      );

  static TextStyle get titleLarge => GoogleFonts.newsreader(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
        height: 1.3,
      );

  static TextStyle get titleMedium => GoogleFonts.newsreader(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
        height: 1.3,
      );

  static TextStyle get titleSmall => GoogleFonts.newsreader(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
        height: 1.3,
      );

  // === TEKS ISI (Source Sans 3, minimal ukuran 16) ===
  static TextStyle get bodyLarge => GoogleFonts.sourceSans3(
        fontSize: 18,
        fontWeight: FontWeight.normal,
        color: AppColors.ink,
        height: 1.5,
      );

  static TextStyle get bodyMedium => GoogleFonts.sourceSans3(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: AppColors.ink,
        height: 1.5,
      );

  static TextStyle get bodySmall => GoogleFonts.sourceSans3(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: AppColors.muted,
        height: 1.4,
      );

  // === LABEL & KONTROL (Source Sans 3) ===
  static TextStyle get buttonPrimary => GoogleFonts.sourceSans3(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.bone,
      );

  static TextStyle get buttonSecondary => GoogleFonts.sourceSans3(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
      );

  static TextStyle get labelLarge => GoogleFonts.sourceSans3(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );

  static TextStyle get labelMedium => GoogleFonts.sourceSans3(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.muted,
      );

  static TextStyle get labelStamp => GoogleFonts.sourceSans3(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      );

  /// Menghasilkan [TextTheme] lengkap untuk Material Theme.
  static TextTheme createTextTheme() {
    return TextTheme(
      displayLarge: headlineLarge,
      displayMedium: headlineMedium,
      displaySmall: headlineSmall,
      headlineLarge: headlineLarge,
      headlineMedium: headlineMedium,
      headlineSmall: headlineSmall,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      titleSmall: titleSmall,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: labelLarge,
      labelMedium: labelMedium,
      labelSmall: labelStamp,
    );
  }
}
