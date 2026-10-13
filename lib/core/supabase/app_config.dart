/// Konfigurasi aplikasi yang dibaca dari environment variables.
class AppConfig {
  AppConfig._();

  static const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// URL proyek Supabase.
  static String get supabaseUrl {
    _validate();
    return _supabaseUrl;
  }

  /// Publishable/Anon Key Supabase.
  static String get supabasePublishableKey {
    _validate();
    return _supabasePublishableKey;
  }

  /// Memvalidasi ketersediaan variabel konfigurasi Supabase.
  /// Melempar [StateError] jika salah satu variabel kosong.
  static void validate() {
    _validate();
  }

  static void _validate() {
    if (_supabaseUrl.isEmpty || _supabasePublishableKey.isEmpty) {
      final List<String> missing = [];
      if (_supabaseUrl.isEmpty) missing.add('SUPABASE_URL');
      if (_supabasePublishableKey.isEmpty) missing.add('SUPABASE_PUBLISHABLE_KEY');
      throw StateError(
        'Konfigurasi Supabase (${missing.join(', ')}) kosong: env.json belum dimuat. '
        'Pastikan aplikasi dijalankan dengan parameter --dart-define-from-file=env.json',
      );
    }
  }
}
