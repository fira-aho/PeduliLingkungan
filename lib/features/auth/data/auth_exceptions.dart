import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception yang dilempar saat kode pengurus tidak valid atau salah.
class KodePengurusSalahException implements Exception {
  final String message;

  const KodePengurusSalahException([
    this.message = 'Kode pengurus tidak valid atau salah.',
  ]);

  @override
  String toString() => message;
}

/// Menerjemahkan [AuthException] dari Supabase ke pesan bahasa Indonesia yang ramah pengguna.
String terjemahkanAuthException(AuthException exception) {
  final message = exception.message.toLowerCase();
  final code = exception.code?.toLowerCase() ?? '';

  // 1. Email atau password salah
  if (code == 'invalid_credentials' ||
      message.contains('invalid login credentials') ||
      message.contains('invalid claim') ||
      message.contains('invalid email or password') ||
      (message.contains('email') &&
          message.contains('password') &&
          message.contains('invalid'))) {
    return 'Email atau kata sandi salah.';
  }

  // 2. Email sudah terdaftar
  if (code == 'user_already_exists' ||
      message.contains('user already registered') ||
      message.contains('already registered') ||
      message.contains('already in use') ||
      message.contains('email already exists')) {
    return 'Email sudah terdaftar. Silakan gunakan email lain atau masuk.';
  }

  // 3. Password terlalu pendek
  if (code == 'weak_password' ||
      message.contains('password should be at least') ||
      message.contains('password is too short') ||
      message.contains('password too short')) {
    return 'Kata sandi terlalu pendek. Minimal 6 karakter.';
  }

  // 4. Pesan umum untuk kesalahan lain
  return 'Terjadi kesalahan autentikasi: ${exception.message}';
}
