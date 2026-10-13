import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/profil.dart';
import 'auth_exceptions.dart';

/// Repository untuk mengelola proses autentikasi dan profil pengguna.
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Memeriksa validitas kode pengurus menggunakan fungsi database `cek_kode_pengurus`.
  Future<bool> cekKodePengurus(String kode) async {
    final result = await _client.rpc(
      'cek_kode_pengurus',
      params: {'p_kode': kode},
    );
    return result == true;
  }

  /// Mendaftarkan pengguna baru.
  /// Jika [kodePengurus] diisi, validasi terlebih dahulu via [cekKodePengurus].
  /// Jika kode salah, melempar [KodePengurusSalahException] dan akun tidak dibuat.
  /// Peran tidak ditentukan oleh aplikasi, melainkan ditentukan oleh server.
  Future<AuthResponse> daftar({
    required String nama,
    required String email,
    required String password,
    String? kodePengurus,
  }) async {
    final kode = kodePengurus?.trim() ?? '';
    if (kode.isNotEmpty) {
      final valid = await cekKodePengurus(kode);
      if (!valid) {
        throw const KodePengurusSalahException();
      }
    }

    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'nama_lengkap': nama,
        'kode_pengurus': kode,
      },
    );
  }

  /// Masuk menggunakan email dan password.
  Future<AuthResponse> masuk({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Keluar dari sesi autentikasi saat ini.
  Future<void> keluar() async {
    await _client.auth.signOut();
  }

  /// Membaca satu baris dari tabel `public.profiles` milik pengguna yang sedang login.
  /// Mengembalikan [Profil] atau `null` jika belum login atau data belum tersedia.
  Future<Profil?> ambilProfil() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }

    final response = await _client
        .from('profiles')
        .select('id, nama_lengkap, role')
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Profil.fromJson(response);
  }
}
