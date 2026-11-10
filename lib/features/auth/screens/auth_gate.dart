import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_controller.dart';
import '../models/peran_pengguna.dart';
import 'kelola_pengguna_screen.dart';
import 'login_screen.dart';

// TODO: AuthGate dan BerandaSementara ini bersifat sementara untuk Fase 1 dan akan diganti oleh router (go_router) serta layar Beranda utama dari paket lain.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    // Jika sedang memuat status/profil saat belum login
    if (authController.isLoading && !authController.isLoggedIn) {
      return const Scaffold(
        backgroundColor: AppColors.bone,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.forest),
        ),
      );
    }

    if (!authController.isLoggedIn) {
      return const LoginScreen();
    }

    // Jika sudah login tetapi profil belum selesai dimuat
    if (authController.profil == null && authController.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.bone,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.forest),
        ),
      );
    }

    return const BerandaSementara();
  }
}

// TODO: Halaman BerandaSementara ini hanya untuk pengujian alur autentikasi dan akan digantikan oleh layar Beranda asli dari paket lain.
class BerandaSementara extends StatelessWidget {
  const BerandaSementara({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final profil = authController.profil;
    final nama = profil?.namaLengkap.isNotEmpty == true
        ? profil!.namaLengkap
        : 'Pengguna';

    final String peranTeks;
    final Color peranWarna;
    switch (profil?.peran) {
      case PeranPengguna.admin:
        peranTeks = 'Admin';
        peranWarna = AppColors.brick;
        break;
      case PeranPengguna.pengurus:
        peranTeks = 'Pengurus';
        peranWarna = AppColors.terracotta;
        break;
      case PeranPengguna.anggota:
      case null:
        peranTeks = 'Anggota';
        peranWarna = AppColors.forest;
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: const Text('Peduli Lingkungan'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3),
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.account_circle_outlined,
                          size: 64,
                          color: AppColors.forest,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          nama,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: peranWarna.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            peranTeks,
                            style: GoogleFonts.sourceSans3(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: peranWarna,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (authController.isAdmin) ...[
                    // TODO: Tombol ini bersifat sementara dan akan diganti kartu di layar Profil dan router dari paket lain.
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const KelolaPenggunaScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.manage_accounts_outlined),
                      label: const Text('Kelola Pengguna'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton.icon(
                    onPressed: authController.isLoading
                        ? null
                        : () => authController.keluar(),
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar'),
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
