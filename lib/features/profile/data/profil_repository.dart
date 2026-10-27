import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

/// Repository untuk mengubah data profil milik pengguna yang sedang login (FR-17).
/// Membaca profil tetap lewat AuthController agar ada satu sumber data.
class ProfilRepository {
  final SupabaseClient _client;

  ProfilRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Email akun yang sedang login, dari sistem autentikasi (bukan tabel profiles).
  String? get emailSaatIni => _client.auth.currentUser?.email;

  /// Mengubah nama lengkap. Aturan akses database hanya mengizinkan baris milik sendiri,
  /// dan kolom `role` memang tidak pernah dikirim dari sini.
  Future<void> ubahNamaLengkap({
    required String id,
    required String namaLengkap,
  }) async {
    await _client
        .from('profiles')
        .update({'nama_lengkap': namaLengkap})
        .eq('id', id);
  }
}
