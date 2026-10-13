import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// Nilai token radius Peduli Lingkungan:
/// Kartu: 12, Tombol dan Input: 8, Tag status: 4. Bentuk pil dilarang.
abstract final class AppRadius {
  static const double card = 12.0;
  static const double button = 8.0;
  static const double input = 8.0;
  static const double statusTag = 4.0;
}

/// Konfigurasi [ThemeData] aplikasi Peduli Lingkungan (Tanah & Daun).
abstract final class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = const ColorScheme.light(
      primary: AppColors.terracotta,
      onPrimary: AppColors.bone,
      secondary: AppColors.forest,
      onSecondary: AppColors.bone,
      surface: AppColors.bone,
      onSurface: AppColors.ink,
      error: AppColors.brick,
      onError: AppColors.bone,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bone,
      textTheme: AppTextStyles.createTextTheme(),

      // FilledButton: terracotta, teks bone, tinggi minimal 52, radius 8
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.bone,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.sourceSans3(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // OutlinedButton: garis dan teks forest, tinggi minimal 48, radius 8
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          side: const BorderSide(
            color: AppColors.forest,
            width: 1.5,
          ),
          minimumSize: const Size(0, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.sourceSans3(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // InputDecorationTheme: isi putih, border border 1.5 px, radius 8
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.fieldWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.border,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.border,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.forest,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.brick,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(
            color: AppColors.brick,
            width: 2.0,
          ),
        ),
        labelStyle: GoogleFonts.sourceSans3(
          fontSize: 16,
          color: AppColors.muted,
        ),
        hintStyle: GoogleFonts.sourceSans3(
          fontSize: 16,
          color: AppColors.muted,
        ),
        errorStyle: GoogleFonts.sourceSans3(
          fontSize: 14,
          color: AppColors.brick,
        ),
      ),

      // CardTheme: cardTint, radius 12, tanpa bayangan
      cardTheme: CardThemeData(
        color: AppColors.cardTint,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        margin: EdgeInsets.zero,
      ),

      // AppBarTheme: latar bone, tanpa bayangan, judul Newsreader berwarna forest
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(
          color: AppColors.forest,
        ),
        titleTextStyle: GoogleFonts.newsreader(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.forest,
        ),
      ),
    );
  }
}
