import 'package:flutter/material.dart';

/// Token warna aplikasi Peduli Lingkungan (Tema: Tanah & Daun).
/// Sumber kebenaran sesuai spesifikasi Fase 0.
abstract final class AppColors {
  /// Latar layar (#F6F1E7)
  static const Color bone = Color(0xFFF6F1E7);

  /// Kartu dan panel (#EDE6D6)
  static const Color cardTint = Color(0xFFEDE6D6);

  /// Judul aksen, navigasi aktif, tag aktif (#1F4D3A)
  static const Color forest = Color(0xFF1F4D3A);

  /// Teks utama (#1E2A24)
  static const Color ink = Color(0xFF1E2A24);

  /// Teks pendukung (#5A645D)
  static const Color muted = Color(0xFF5A645D);

  /// Border input (#8A8372)
  static const Color border = Color(0xFF8A8372);

  /// HANYA untuk satu aksi utama per layar (FilledButton) (#B04426)
  static const Color terracotta = Color(0xFFB04426);

  /// Error dan status ditolak / dibatalkan (#9E3B22)
  static const Color brick = Color(0xFF9E3B22);

  /// Panel pengantar (#E3EADF)
  static const Color introTint = Color(0xFFE3EADF);

  /// Latar bidang input (Putih / Field White)
  static const Color fieldWhite = Color(0xFFFFFFFF);
}
