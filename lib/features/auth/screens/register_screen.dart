import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_controller.dart';
import '../widgets/auth_text_field.dart';

/// Layar Pendaftaran (Register) aplikasi Peduli Lingkungan.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _kodePengurusController = TextEditingController();

  String? _namaError;
  String? _emailError;
  String? _passwordError;
  String? _kodePengurusError;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _kodePengurusController.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _namaError = null;
      _emailError = null;
      _passwordError = null;
      _kodePengurusError = null;
    });

    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    bool isValid = true;

    // Validasi Nama lengkap: wajib
    if (nama.isEmpty) {
      _namaError = 'Nama lengkap wajib diisi.';
      isValid = false;
    }

    // Validasi Email: wajib & format benar
    if (email.isEmpty) {
      _emailError = 'Email wajib diisi.';
      isValid = false;
    } else {
      final emailRegex =
          RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailRegex.hasMatch(email)) {
        _emailError = 'Format email tidak valid.';
        isValid = false;
      }
    }

    // Validasi Password: minimal 8 karakter
    if (password.isEmpty) {
      _passwordError = 'Password wajib diisi.';
      isValid = false;
    } else if (password.length < 8) {
      _passwordError = 'Password minimal 8 karakter.';
      isValid = false;
    }

    setState(() {});
    return isValid;
  }

  Future<void> _handleRegister() async {
    final authController = context.read<AuthController>();
    authController.bersihkanError();

    if (!_validate()) return;

    final success = await authController.daftar(
      nama: _namaController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      kodePengurus: _kodePengurusController.text.trim(),
    );

    if (!mounted) return;

    if (!success) {
      // Cek apakah kesalahan berasal dari kode pengurus yang tidak valid
      final currentError = authController.errorMessage;
      if (currentError != null &&
          currentError.toLowerCase().contains('kode pengurus')) {
        setState(() {
          _kodePengurusError =
              'Kode Pengurus tidak sesuai. Periksa kembali atau kosongkan kolom ini.';
        });
        authController.bersihkanError();
      }
    } else {
      // Jika berhasil mendaftar dan masuk, tutup layar pendaftaran
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final isLoading = authController.isLoading;

    return Scaffold(
      backgroundColor: AppColors.bone,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Tombol Navigasi 'Kembali' (Area sentuh minimal 48 px tinggi)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        authController.bersihkanError();
                        Navigator.of(context).pop();
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back,
                                size: 20,
                                color: AppColors.forest,
                              ),
                              const SizedBox(width: 8),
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
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header: Judul & Kalimat Pengantar
                  Text(
                    'Buat akun',
                    style: AppTextStyles.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Daftar untuk mengikuti aksi bersih-bersih di sekitarmu.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kolom Nama lengkap
                  AuthTextField(
                    label: 'Nama lengkap',
                    hintText: 'Nama Lengkap',
                    controller: _namaController,
                    errorText: _namaError,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    onChanged: (_) {
                      if (_namaError != null) {
                        setState(() => _namaError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 18),

                  // Kolom Email
                  AuthTextField(
                    label: 'Email',
                    hintText: 'email@example.com',
                    controller: _emailController,
                    errorText: _emailError,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 18),

                  // Kolom Password
                  AuthTextField(
                    label: 'Password',
                    hintText: 'Password',
                    helperText: 'Minimal 8 karakter.',
                    controller: _passwordController,
                    errorText: _passwordError,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 22),

                  // Panel Khusus 'Kode Pengurus (opsional)'
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.shield_outlined,
                              size: 20,
                              color: AppColors.forest,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Kode Pengurus (opsional)',
                              style: GoogleFonts.sourceSans3(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.forest,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AuthTextField(
                          hintText: 'Kode pengurus',
                          helperText:
                              'Isi hanya jika kamu ditunjuk sebagai pengurus. Kosongkan jika bukan.',
                          controller: _kodePengurusController,
                          errorText: _kodePengurusError,
                          textInputAction: TextInputAction.done,
                          enabled: !isLoading,
                          onSubmitted: (_) => _handleRegister(),
                          onChanged: (_) {
                            if (_kodePengurusError != null) {
                              setState(() => _kodePengurusError = null);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Pesan error umum dari AuthController di atas tombol
                  if (authController.errorMessage != null &&
                      authController.errorMessage!.isNotEmpty &&
                      _kodePengurusError == null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brick.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.brick.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 20,
                            color: AppColors.brick,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              authController.errorMessage!,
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
                    const SizedBox(height: 16),
                  ],

                  // Tombol Utama Daftar
                  FilledButton(
                    onPressed: isLoading ? null : _handleRegister,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.bone,
                            ),
                          )
                        : const Text('Daftar'),
                  ),
                  const SizedBox(height: 24),

                  // Footer: Tautan ke Masuk
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Sudah punya akun? ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(4),
                            onTap: () {
                              authController.bersihkanError();
                              Navigator.of(context).pop();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 12,
                              ),
                              child: Text(
                                'Masuk',
                                style: GoogleFonts.sourceSans3(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.forest,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
