import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_controller.dart';

/// Layar 1: Splash. Tampil selama status login dan profil sedang diperiksa.
/// Perpindahan ke Login atau Beranda diatur oleh router (lib/core/router), bukan oleh layar ini.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Batas tunggu sebelum menampilkan pilihan Coba Lagi, misalnya saat profil gagal dimuat.
  static const _batasTunggu = Duration(seconds: 10);

  Timer? _timer;
  bool _terlaluLama = false;

  @override
  void initState() {
    super.initState();
    _mulaiTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _mulaiTimer() {
    _timer?.cancel();
    _timer = Timer(_batasTunggu, () {
      if (mounted) setState(() => _terlaluLama = true);
    });
  }

  void _cobaLagi() {
    setState(() => _terlaluLama = false);
    _mulaiTimer();
    context.read<AuthController>().ambilProfil();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Peduli\nLingkungan', style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(
                        'Aksi bersih-bersih lingkungan, terjadwal dan terdokumentasi.',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              _terlaluLama ? _panelGagal() : _panelMemuat(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panelMemuat() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MEMUAT...',
          style: AppTextStyles.labelMedium.copyWith(letterSpacing: 1.0),
        ),
        const SizedBox(height: 8),
        const LinearProgressIndicator(
          minHeight: 4,
          backgroundColor: AppColors.cardTint,
          color: AppColors.forest,
        ),
      ],
    );
  }

  Widget _panelGagal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Profil gagal dimuat', style: AppTextStyles.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Periksa koneksi internetmu, lalu coba lagi.',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            OutlinedButton(
              onPressed: _cobaLagi,
              child: const Text('Coba Lagi'),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () => context.read<AuthController>().keluar(),
              style: TextButton.styleFrom(foregroundColor: AppColors.brick),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ],
    );
  }
}
