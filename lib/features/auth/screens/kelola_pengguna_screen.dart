import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../data/auth_controller.dart';
import '../data/auth_repository.dart';
import '../models/pengguna_admin.dart';
import '../models/peran_pengguna.dart';
import '../widgets/dialog_ubah_peran.dart';

/// Pilihan filter peran pada layar Kelola Pengguna.
enum FilterPeran {
  semua('Semua'),
  anggota('Anggota'),
  pengurus('Pengurus');

  final String label;
  const FilterPeran(this.label);
}

/// Layar 26: Kelola Pengguna (khusus peran Admin).
/// Memuat daftar pengguna, mencari berdasarkan nama atau email,
/// memfilter berdasarkan peran, serta mempromosikan/menurunkan peran pengguna.
class KelolaPenggunaScreen extends StatefulWidget {
  final AuthRepository? repository;

  const KelolaPenggunaScreen({
    super.key,
    this.repository,
  });

  @override
  State<KelolaPenggunaScreen> createState() => _KelolaPenggunaScreenState();
}

class _KelolaPenggunaScreenState extends State<KelolaPenggunaScreen> {
  final _searchController = TextEditingController();
  FilterPeran _filterPeran = FilterPeran.semua;

  List<PenggunaAdmin> _daftarPengguna = [];
  bool _memuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _muatPengguna();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _ambilPesanError(Object e) {
    if (e is PostgrestException) {
      return e.message;
    }
    final teks = e.toString();
    if (teks.startsWith('Exception: ')) {
      return teks.substring(11);
    }
    return teks;
  }

  Future<void> _muatPengguna() async {
    setState(() {
      _memuat = true;
      _pesanError = null;
    });

    try {
      final repo = widget.repository ?? AuthRepository();
      final hasil = await repo.daftarPengguna();
      if (mounted) {
        setState(() {
          _daftarPengguna = hasil;
          _memuat = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _pesanError = _ambilPesanError(e);
          _memuat = false;
        });
      }
    }
  }

  List<PenggunaAdmin> get _daftarTersaring {
    final query = _searchController.text.trim().toLowerCase();

    return _daftarPengguna.where((pengguna) {
      // 1. Filter peran
      if (_filterPeran == FilterPeran.anggota &&
          pengguna.peran != PeranPengguna.anggota) {
        return false;
      }
      if (_filterPeran == FilterPeran.pengurus &&
          pengguna.peran != PeranPengguna.pengurus) {
        return false;
      }

      // 2. Pencarian nama atau email (case-insensitive)
      if (query.isNotEmpty) {
        final namaCocok = pengguna.namaLengkap.toLowerCase().contains(query);
        final emailCocok = pengguna.email.toLowerCase().contains(query);
        if (!namaCocok && !emailCocok) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  String _formatTanggal(DateTime tanggal) {
    try {
      return DateFormat('d MMM yyyy', 'id_ID').format(tanggal);
    } catch (_) {
      return DateFormat('d MMM yyyy').format(tanggal);
    }
  }

  String _hitungInisial(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty).toList();
    if (kata.isEmpty) return '?';
    if (kata.length == 1) {
      final kataPertama = kata[0];
      return kataPertama
          .substring(0, kataPertama.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${kata[0][0]}${kata[1][0]}'.toUpperCase();
  }

  Future<void> _ubahPeran(
    PenggunaAdmin pengguna,
    PeranPengguna peranBaru,
  ) async {
    final berhasil = await DialogUbahPeran.tampilkan(
      context,
      pengguna: pengguna,
      peranBaru: peranBaru,
      repository: widget.repository,
    );

    if (berhasil == true && mounted) {
      await _muatPengguna();
      if (mounted) {
        final peranTeks =
            peranBaru == PeranPengguna.pengurus ? 'Pengurus' : 'Anggota';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Peran ${pengguna.namaLengkap} diubah menjadi $peranTeks',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.bone),
            ),
            backgroundColor: AppColors.forest,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    // Proteksi akses kenyamanan di sisi aplikasi
    if (!authController.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.bone,
        appBar: AppBar(
          title: const Text('Kelola Pengguna'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Halaman ini hanya untuk Admin.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Kolom Pencarian
                  Text(
                    'Cari nama atau email',
                    style: AppTextStyles.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau email...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.muted,
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              tooltip: 'Hapus pencarian',
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Kontrol Segmen Filter Peran
                  Row(
                    children: FilterPeran.values.map((filter) {
                      final terpilih = _filterPeran == filter;
                      final isLast = filter == FilterPeran.values.last;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: isLast ? 0 : 8.0),
                          child: SizedBox(
                            height: 48,
                            child: Material(
                              color: terpilih
                                  ? AppColors.forest
                                  : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.button),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _filterPeran = filter;
                                  });
                                },
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                                child: Container(
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.button),
                                    border: terpilih
                                        ? null
                                        : Border.all(color: AppColors.border),
                                  ),
                                  child: Text(
                                    filter.label,
                                    style: terpilih
                                        ? AppTextStyles.buttonPrimary
                                        : AppTextStyles.buttonSecondary
                                            .copyWith(color: AppColors.ink),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // Daftar Pengguna / Kondisi Layar
                  Expanded(
                    child: _bangunKonten(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bangunKonten() {
    // 1. Kondisi Memuat
    if (_memuat) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: CircularProgressIndicator(color: AppColors.forest),
        ),
      );
    }

    // 2. Kondisi Error
    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.brick,
              ),
              const SizedBox(height: 16),
              Text(
                _pesanError!,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.brick),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _muatPengguna,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Kondisi Daftar Kosong dari database
    if (_daftarPengguna.isEmpty) {
      return RefreshIndicator(
        color: AppColors.forest,
        onRefresh: _muatPengguna,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 48,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pengguna',
                    style: AppTextStyles.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Daftar pengguna terdaftar akan muncul di sini.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4. Kondisi Pencarian atau Filter Tanpa Hasil (S5)
    final hasil = _daftarTersaring;
    if (hasil.isEmpty) {
      return RefreshIndicator(
        color: AppColors.forest,
        onRefresh: _muatPengguna,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tidak ada pengguna yang cocok',
                    style: AppTextStyles.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Coba kata kunci lain atau ubah filter.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 5. Daftar Baris Pengguna
    return RefreshIndicator(
      color: AppColors.forest,
      onRefresh: _muatPengguna,
      child: ListView.separated(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: hasil.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          thickness: 1,
          color: AppColors.border.withValues(alpha: 0.3),
        ),
        itemBuilder: (context, index) {
          final pengguna = hasil[index];
          return _BarisPengguna(
            pengguna: pengguna,
            inisial: _hitungInisial(pengguna.namaLengkap),
            tanggalFormat: _formatTanggal(pengguna.dibuatPada),
            onUbahPeran: _ubahPeran,
          );
        },
      ),
    );
  }
}

/// Baris tampilan per pengguna dalam daftar Kelola Pengguna.
class _BarisPengguna extends StatelessWidget {
  final PenggunaAdmin pengguna;
  final String inisial;
  final String tanggalFormat;
  final void Function(PenggunaAdmin pengguna, PeranPengguna peranBaru)
      onUbahPeran;

  const _BarisPengguna({
    required this.pengguna,
    required this.inisial,
    required this.tanggalFormat,
    required this.onUbahPeran,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar inisial
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardTint,
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  inisial,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.forest,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Identitas: Nama, Email, Tanggal Bergabung
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pengguna.namaLengkap.isNotEmpty
                          ? pengguna.namaLengkap
                          : '(Tanpa nama)',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pengguna.email,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bergabung $tanggalFormat',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tag peran
              _TagPeranPengguna(peran: pengguna.peran),
            ],
          ),
          // Tombol aksi peran:
          // Anggota -> 'Jadikan Pengurus'
          // Pengurus -> 'Jadikan Anggota'
          // Admin -> Tidak punya tombol
          if (pengguna.peran == PeranPengguna.anggota) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => onUbahPeran(pengguna, PeranPengguna.pengurus),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Jadikan Pengurus'),
            ),
          ] else if (pengguna.peran == PeranPengguna.pengurus) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => onUbahPeran(pengguna, PeranPengguna.anggota),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Jadikan Anggota'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tag peran pengguna dengan teks dan tampilan berbeda (bukan hanya warna).
class _TagPeranPengguna extends StatelessWidget {
  final PeranPengguna peran;

  const _TagPeranPengguna({required this.peran});

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      IconData ikon,
      Color warnaTeks,
      Color? warnaLatar,
      Border border
    ) = switch (peran) {
      PeranPengguna.admin => (
          'Admin',
          Icons.admin_panel_settings_outlined,
          AppColors.ink,
          AppColors.cardTint,
          Border.all(color: AppColors.ink, width: 1.5),
        ),
      PeranPengguna.pengurus => (
          'Pengurus',
          Icons.shield_outlined,
          AppColors.bone,
          AppColors.forest,
          Border.all(color: AppColors.forest),
        ),
      PeranPengguna.anggota => (
          'Anggota',
          Icons.person_outline,
          AppColors.ink,
          null,
          Border.all(color: AppColors.border),
        ),
    };

    return Semantics(
      label: 'Peran $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: warnaLatar,
          borderRadius: BorderRadius.circular(AppRadius.statusTag),
          border: border,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 14, color: warnaTeks),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelStamp.copyWith(
                color: warnaTeks,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
