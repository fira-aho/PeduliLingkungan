import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/profil.dart';
import 'auth_exceptions.dart';
import 'auth_repository.dart';

/// Controller autentikasi berbasis [ChangeNotifier] untuk manajemen state pengguna.
class AuthController extends ChangeNotifier {
  final AuthRepository _repository;
  final SupabaseClient _client;

  Profil? _profil;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<AuthState>? _authSubscription;
  bool _disposed = false;

  AuthController({
    AuthRepository? repository,
    SupabaseClient? client,
  })  : _repository = repository ?? AuthRepository(),
        _client = client ?? supabase {
    _init();
  }

  /// Profil pengguna yang sedang aktif (null jika belum login atau belum dimuat).
  Profil? get profil => _profil;

  /// Status apakah sedang melakukan proses request (loading).
  bool get isLoading => _isLoading;

  /// Pesan kesalahan terakhir (null jika tidak ada error).
  String? get errorMessage => _errorMessage;

  /// Status apakah ada pengguna yang sedang login di Supabase.
  bool get isLoggedIn => _client.auth.currentUser != null;

<<<<<<< HEAD
  /// Status apakah pengguna yang login memiliki peran Pengurus **atau Admin**.
  /// Sesuai ERD versi 3: Admin memiliki seluruh hak Pengurus.
  /// Gunakan getter ini untuk semua pengecekan hak Pengurus (buat/ubah/batalkan event, dll.).
  bool get isPengurus =>
      _profil?.peran == PeranPengguna.pengurus ||
      _profil?.peran == PeranPengguna.admin;

  /// Status apakah pengguna yang login memiliki peran Admin saja.
  /// Gunakan hanya untuk fitur eksklusif Admin (layar Kelola Pengguna, fungsi ubah_peran).
  bool get isAdmin => _profil?.peran == PeranPengguna.admin;
=======
  /// Status apakah pengguna yang login memiliki peran Admin.
  bool get isAdmin => _profil?.peran == PeranPengguna.admin;

  /// Status apakah pengguna yang login memiliki peran tepat Pengurus.
  bool get isPengurus => _profil?.peran == PeranPengguna.pengurus;
>>>>>>> main

  /// Status apakah pengguna yang login memiliki peran Pengelola (Pengurus atau Admin).
  bool get isPengelola =>
      _profil?.peran == PeranPengguna.pengurus ||
      _profil?.peran == PeranPengguna.admin;

  /// Status apakah pengguna yang login memiliki peran Anggota.
  bool get isAnggota => _profil?.peran == PeranPengguna.anggota;

  void _init() {
    _authSubscription = _client.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (session == null) {
        _profil = null;
        notifyListeners();
      } else {
        await ambilProfil();
      }
    });

    if (_client.auth.currentUser != null) {
      ambilProfil();
    }
  }

  /// Mengambil profil pengguna dari tabel profiles di database.
  Future<void> ambilProfil() async {
    try {
      _profil = await _repository.ambilProfil();
    } catch (e) {
      // Abaikan agar error pengambilan profil tidak merusak alur autentikasi
    }
    notifyListeners();
  }

  /// Mendaftarkan akun baru.
  Future<bool> daftar({
    required String nama,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _repository.daftar(
        nama: nama,
        email: email,
        password: password,
      );
      await ambilProfil();
      return true;
    } on AuthException catch (e) {
      _errorMessage = terjemahkanAuthException(e);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Masuk dengan email dan password.
  Future<bool> masuk({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _repository.masuk(
        email: email,
        password: password,
      );
      await ambilProfil();
      return true;
    } on AuthException catch (e) {
      _errorMessage = terjemahkanAuthException(e);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Keluar dari sesi login saat ini.
  Future<void> keluar() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _repository.keluar();
      _profil = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Menghapus pesan error yang tersimpan.
  void bersihkanError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
