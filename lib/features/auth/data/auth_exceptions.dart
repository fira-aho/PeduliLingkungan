import 'package:supabase_flutter/supabase_flutter.dart';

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

  // 4. Password baru sama dengan password lama
  if (code == 'same_password' ||
      message.contains('same_password') ||
      message.contains('same password') ||
      message.contains('different from the old password')) {
    return 'Password baru tidak boleh sama dengan password saat ini.';
  }

  // 5. Pesan umum untuk kesalahan lain
  return 'Terjadi kesalahan autentikasi: ${exception.message}';
}

/// Menerjemahkan [PostgrestException] dari pemanggilan fungsi database menjadi pesan untuk pengguna.
/// Pesan dari server sudah berbahasa Indonesia, jadi tampilkan apa adanya,
/// dan gunakan pesan umum 'Terjadi kesalahan. Coba lagi.' jika pesannya kosong.
String terjemahkanPostgrestException(PostgrestException exception) {
  final message = exception.message.trim();
  if (message.isEmpty) {
    return 'Terjadi kesalahan. Coba lagi.';
  }
  return message;
}
