import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/pengguna_admin.dart';
import '../models/profil.dart';
import 'auth_exceptions.dart';

/// Repository untuk mengelola proses autentikasi dan profil pengguna.
class AuthRepository {
  final SupabaseClient? _customClient;

  AuthRepository({SupabaseClient? client}) : _customClient = client;

  SupabaseClient get _client => _customClient ?? supabase;

  /// Mendaftarkan pengguna baru.
  /// Semua akun baru berperan Anggota. Aplikasi tidak mengirim peran atau kode.
  Future<AuthResponse> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'nama_lengkap': nama,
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

  /// Mengambil daftar seluruh pengguna dari database melalui RPC `daftar_pengguna`.
  /// Hanya dapat dipanggil oleh pengguna dengan peran Admin.
  Future<List<PenggunaAdmin>> daftarPengguna() async {
    final response = await _client.rpc('daftar_pengguna');
    final list = response as List<dynamic>;
    return list
        .map((item) => PenggunaAdmin.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengubah peran pengguna target melalui RPC `ubah_peran`.
  /// Hanya mengizinkan peran `anggota` atau `pengurus`.
  /// Melempar [ArgumentError] jika [peranBaru] adalah `admin`.
  Future<void> ubahPeran({
    required String userId,
    required PeranPengguna peranBaru,
  }) async {
    if (peranBaru == PeranPengguna.admin) {
      throw ArgumentError('Peran baru hanya boleh anggota atau pengurus.');
    }
    if (peranBaru != PeranPengguna.anggota &&
        peranBaru != PeranPengguna.pengurus) {
      throw ArgumentError('Hanya peran anggota atau pengurus yang diizinkan.');
    }

    final peranString =
        peranBaru == PeranPengguna.pengurus ? 'pengurus' : 'anggota';

    await _client.rpc(
      'ubah_peran',
      params: {
        'p_user_id': userId,
        'p_peran_baru': peranString,
      },
    );
  }

  /// Mengganti password pengguna yang sedang login (FR-38).
  ///
  /// Alur:
  /// 1. Mengambil email pengguna aktif dari [currentUser].
  /// 2. Memverifikasi [passwordSaatIni] dengan memanggil [signInWithPassword].
  /// 3. Memperbarui password ke [passwordBaru] dengan memanggil [updateUser].
  Future<void> gantiPassword({
    required String passwordSaatIni,
    required String passwordBaru,
  }) async {
    final email = _client.auth.currentUser?.email;
    if (email == null) {
      throw const AuthException('Sesi tidak ditemukan. Silakan masuk kembali.');
    }

    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: passwordSaatIni,
      );
    } on AuthException catch (e) {
      final code = e.code?.toLowerCase() ?? '';
      final message = e.message.toLowerCase();
      if (code == 'invalid_credentials' ||
          message.contains('invalid login credentials') ||
          message.contains('invalid credential') ||
          message.contains('invalid claim') ||
          message.contains('invalid email or password') ||
          message.contains('invalid password') ||
          (message.contains('password') && message.contains('invalid')) ||
          terjemahkanAuthException(e) == 'Email atau kata sandi salah.') {
        throw const AuthException('Password saat ini salah.');
      }
      throw AuthException(terjemahkanAuthException(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const AuthException(
        'Gagal memverifikasi password. Periksa koneksi internetmu, lalu coba lagi.',
      );
    }

    try {
      await _client.auth.updateUser(
        UserAttributes(password: passwordBaru),
      );
    } on AuthException catch (e) {
      final code = e.code?.toLowerCase() ?? '';
      final message = e.message.toLowerCase();
      if (code == 'same_password' ||
          message.contains('same_password') ||
          message.contains('same password') ||
          message.contains('should be different') ||
          message.contains('new password should be different from the old password')) {
        throw const AuthException(
          'Password baru tidak boleh sama dengan password saat ini.',
        );
      }
      if (code == 'weak_password' ||
          message.contains('password should be at least') ||
          message.contains('password is too short') ||
          message.contains('password too short')) {
        throw const AuthException('Kata sandi terlalu pendek. Minimal 6 karakter.');
      }
      throw AuthException(terjemahkanAuthException(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const AuthException(
        'Gagal memperbarui password. Periksa koneksi internetmu, lalu coba lagi.',
      );
    }
  }
}
