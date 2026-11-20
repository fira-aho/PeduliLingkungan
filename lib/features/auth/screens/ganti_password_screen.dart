import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_text_field.dart';

/// Layar 27: Ganti Password (FR-38).
/// Terbuka untuk semua pengguna yang telah login (Anggota, Pengurus, Admin).
/// Memeriksa password saat ini terlebih dahulu sebelum menyimpan password baru.
class GantiPasswordScreen extends StatefulWidget {
  final AuthRepository? repository;

  const GantiPasswordScreen({
    super.key,
    this.repository,
  });

  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final _passwordSaatIniController = TextEditingController();
  final _passwordBaruController = TextEditingController();
  final _ulangiPasswordBaruController = TextEditingController();

  bool _sembunyikanPasswordSaatIni = true;
  bool _sembunyikanPasswordBaru = true;
  bool _sembunyikanUlangiPasswordBaru = true;

  String? _errorPasswordSaatIni;
  String? _errorPasswordBaru;
  String? _errorUlangiPasswordBaru;
  String? _pesanErrorUmum;

  bool _memuat = false;

  @override
  void dispose() {
    _passwordSaatIniController.dispose();
    _passwordBaruController.dispose();
    _ulangiPasswordBaruController.dispose();
    super.dispose();
  }

  void _kembali() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Rute.profil);
    }
  }

  String _ambilPesanError(Object e) {
    if (e is AuthException) {
      return e.message;
    }
    if (e is PostgrestException) {
      return e.message;
    }
    final teks = e.toString();
    if (teks.startsWith('Exception: ')) {
      return teks.substring(11);
    }
    return teks;
  }

  bool _validasi() {
    setState(() {
      _errorPasswordSaatIni = null;
      _errorPasswordBaru = null;
      _errorUlangiPasswordBaru = null;
      _pesanErrorUmum = null;
    });

    final passwordSaatIni = _passwordSaatIniController.text;
    final passwordBaru = _passwordBaruController.text;
    final ulangiPasswordBaru = _ulangiPasswordBaruController.text;
    bool valid = true;

    if (passwordSaatIni.isEmpty) {
      _errorPasswordSaatIni = 'Password saat ini wajib diisi.';
      valid = false;
    }

    if (passwordBaru.isEmpty) {
      _errorPasswordBaru = 'Password baru wajib diisi.';
      valid = false;
    } else if (passwordBaru.length < 6) {
      _errorPasswordBaru = 'Password baru minimal 6 karakter.';
      valid = false;
    }

    if (ulangiPasswordBaru.isEmpty) {
      _errorUlangiPasswordBaru = 'Ulangi password baru wajib diisi.';
      valid = false;
    } else if (ulangiPasswordBaru != passwordBaru) {
      _errorUlangiPasswordBaru =
          'Ulangi password baru harus sama dengan password baru.';
      valid = false;
    }

    setState(() {});
    return valid;
  }

  Future<void> _simpan() async {
    if (_memuat) return;
    if (!_validasi()) return;

    setState(() {
      _memuat = true;
      _pesanErrorUmum = null;
    });

    try {
      final repo = widget.repository ?? AuthRepository();
      await repo.gantiPassword(
        passwordSaatIni: _passwordSaatIniController.text,
        passwordBaru: _passwordBaruController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Password berhasil diperbarui.',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.bone),
          ),
          backgroundColor: AppColors.forest,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
      );

      _kembali();
    } catch (e) {
      if (!mounted) return;
      final pesan = _ambilPesanError(e);
      setState(() {
        _pesanErrorUmum = pesan;
        if (pesan == 'Password saat ini salah.') {
          _errorPasswordSaatIni = pesan;
        } else if (pesan ==
            'Password baru tidak boleh sama dengan password saat ini.') {
          _errorPasswordBaru = pesan;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _memuat = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.button),
              onTap: _kembali,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_back,
                      size: 20,
                      color: AppColors.forest,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Kembali',
                      style: GoogleFonts.sourceSans3(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Ganti Password',
                style: AppTextStyles.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.border.withValues(alpha: 0.3),
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kartu informasi di bagian atas
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardTint,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lock_reset,
                          color: AppColors.forest,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Masukkan password saat ini untuk verifikasi, lalu buat password baru minimal 6 karakter.',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_pesanErrorUmum != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.brick.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        border: Border.all(
                          color: AppColors.brick.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.brick,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _pesanErrorUmum!,
                              style: GoogleFonts.sourceSans3(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brick,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Kolom 1: Password saat ini
                  AuthTextField(
                    label: 'Password saat ini',
                    hintText: 'Masukkan password saat ini',
                    controller: _passwordSaatIniController,
                    obscureText: _sembunyikanPasswordSaatIni,
                    errorText: _errorPasswordSaatIni,
                    enabled: !_memuat,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_errorPasswordSaatIni != null) {
                        setState(() => _errorPasswordSaatIni = null);
                      }
                    },
                    suffix: IconButton(
                      icon: Icon(
                        _sembunyikanPasswordSaatIni
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _sembunyikanPasswordSaatIni =
                              !_sembunyikanPasswordSaatIni;
                        });
                      },
                      tooltip: _sembunyikanPasswordSaatIni
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Kolom 2: Password baru
                  AuthTextField(
                    label: 'Password baru',
                    hintText: 'Minimal 6 karakter',
                    controller: _passwordBaruController,
                    obscureText: _sembunyikanPasswordBaru,
                    errorText: _errorPasswordBaru,
                    enabled: !_memuat,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_errorPasswordBaru != null) {
                        setState(() => _errorPasswordBaru = null);
                      }
                    },
                    suffix: IconButton(
                      icon: Icon(
                        _sembunyikanPasswordBaru
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _sembunyikanPasswordBaru = !_sembunyikanPasswordBaru;
                        });
                      },
                      tooltip: _sembunyikanPasswordBaru
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Kolom 3: Ulangi password baru
                  AuthTextField(
                    label: 'Ulangi password baru',
                    hintText: 'Ketik ulang password baru',
                    controller: _ulangiPasswordBaruController,
                    obscureText: _sembunyikanUlangiPasswordBaru,
                    errorText: _errorUlangiPasswordBaru,
                    enabled: !_memuat,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _simpan(),
                    onChanged: (_) {
                      if (_errorUlangiPasswordBaru != null) {
                        setState(() => _errorUlangiPasswordBaru = null);
                      }
                    },
                    suffix: IconButton(
                      icon: Icon(
                        _sembunyikanUlangiPasswordBaru
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _sembunyikanUlangiPasswordBaru =
                              !_sembunyikanUlangiPasswordBaru;
                        });
                      },
                      tooltip: _sembunyikanUlangiPasswordBaru
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardTint,
          border: Border(
            top: BorderSide(
              color: AppColors.border.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: TombolUtama(
                  label: 'Simpan Password Baru',
                  ikonAwal: Icons.check,
                  memuat: _memuat,
                  onPressed: _memuat ? null : _simpan,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
