import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/models/profil.dart';
import '../../auth/widgets/auth_text_field.dart';
import '../data/profil_repository.dart';

/// Layar 7: Profil (frame 7 untuk Anggota, F13 untuk Pengurus, F16 untuk Admin).
/// Menampilkan identitas dan peran, tautan Ganti Password (semua peran), kartu Kelola Pengguna
/// (khusus Admin), mengubah nama lengkap, dan tombol Keluar.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _repository = ProfilRepository();
  final _namaController = TextEditingController();
  late final _emailController = TextEditingController(text: _repository.emailSaatIni ?? '');

  String? _namaTersimpan;
  bool _menyimpan = false;
  String? _errorSimpan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Isi kolom nama dengan data terbaru dari server, kecuali pengguna sedang mengetik perubahan.
    final namaServer = context.watch<AuthController>().profil?.namaLengkap;
    if (namaServer != null && namaServer != _namaTersimpan) {
      final belumDiubah = _namaTersimpan == null || _namaController.text.trim() == _namaTersimpan;
      _namaTersimpan = namaServer;
      if (belumDiubah) _namaController.text = namaServer;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  bool get _adaPerubahan {
    final nama = _namaController.text.trim();
    return nama.isNotEmpty && nama != _namaTersimpan;
  }

  Future<void> _simpan(Profil profil) async {
    final authController = context.read<AuthController>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _menyimpan = true;
      _errorSimpan = null;
    });

    try {
      await _repository.ubahNamaLengkap(
        id: profil.id,
        namaLengkap: _namaController.text.trim(),
      );
      await authController.ambilProfil();
      messenger.showSnackBar(
        const SnackBar(content: Text('Perubahan disimpan.')),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _errorSimpan = 'Gagal menyimpan. Periksa koneksi internetmu, lalu coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final profil = authController.profil;
    if (profil == null) return const SizedBox.shrink();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
              ),
            ),
            child: Text('Profil', style: AppTextStyles.headlineMedium),
          ),
          const SizedBox(height: 20),
          _KartuIdentitas(
            profil: profil,
            email: _emailController.text,
          ),
          if (profil.peran == PeranPengguna.admin) ...[
            const SizedBox(height: 20),
            _KartuKelolaPengguna(onTap: () => context.push(Rute.kelolaPengguna)),
          ],
          const SizedBox(height: 20),
          _BarisGantiPassword(onTap: () => context.push(Rute.gantiPassword)),
          const SizedBox(height: 20),
          Row(
            children: [
              Text('Data diri', style: AppTextStyles.titleMedium),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(
            label: 'Nama lengkap',
            hintText: 'Masukkan nama lengkap',
            controller: _namaController,
            enabled: !_menyimpan,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _errorSimpan = null),
          ),
          const SizedBox(height: 16),
          AuthTextField(
            label: 'Email',
            controller: _emailController,
            enabled: false,
            helperText: 'Email tidak dapat diubah.',
            suffix: const Icon(Icons.lock_outline, size: 18, color: AppColors.border),
          ),
          const SizedBox(height: 24),
          TombolUtama(
            label: 'Simpan Perubahan',
            memuat: _menyimpan,
            onPressed: _adaPerubahan ? () => _simpan(profil) : null,
          ),
          const SizedBox(height: 6),
          if (_errorSimpan != null)
            Text(
              _errorSimpan!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.brick),
            )
          else if (!_adaPerubahan)
            Text(
              'Belum ada perubahan.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
              ),
            ),
            child: TextButton.icon(
              onPressed: authController.isLoading ? null : authController.keluar,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brick,
                minimumSize: const Size.fromHeight(48),
                textStyle: AppTextStyles.labelLarge,
              ),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Keluar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu "Kelola Pengguna" khusus Admin (F16), membuka layar 26.
class _KartuKelolaPengguna extends StatelessWidget {
  final VoidCallback onTap;

  const _KartuKelolaPengguna({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.border.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  child: const Icon(Icons.manage_accounts_outlined, size: 24, color: AppColors.forest),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Pengguna',
                        style: AppTextStyles.titleMedium.copyWith(color: AppColors.ink),
                      ),
                      const SizedBox(height: 2),
                      Text('Ubah peran anggota dan pengurus.', style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 22, color: AppColors.border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris "Ganti Password" untuk semua peran, membuka layar 27.
class _BarisGantiPassword extends StatelessWidget {
  final VoidCallback onTap;

  const _BarisGantiPassword({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, size: 20, color: AppColors.ink),
                const SizedBox(width: 12),
                Expanded(child: Text('Ganti Password', style: AppTextStyles.labelLarge)),
                const Icon(Icons.chevron_right, size: 20, color: AppColors.border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu identitas: inisial nama, nama lengkap, email, dan tag peran.
class _KartuIdentitas extends StatelessWidget {
  final Profil profil;
  final String email;

  const _KartuIdentitas({
    required this.profil,
    required this.email,
  });

  String get _inisial {
    final kata = profil.namaLengkap.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final peranTeks = switch (profil.peran) {
      PeranPengguna.anggota => 'ANGGOTA',
      PeranPengguna.pengurus => 'PENGURUS',
      PeranPengguna.admin => 'ADMIN',
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.border.withValues(alpha: 0.25),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            ),
            child: Text(
              _inisial,
              style: AppTextStyles.labelLarge.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profil.namaLengkap,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(email, style: AppTextStyles.bodySmall),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.bone,
              borderRadius: BorderRadius.circular(AppRadius.statusTag),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.badge_outlined, size: 15, color: AppColors.forest),
                const SizedBox(width: 6),
                Text(
                  peranTeks,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.forest,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
