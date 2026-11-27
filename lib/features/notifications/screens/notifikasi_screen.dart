import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../proposals/data/usulan_controller.dart';
import '../../proposals/screens/detail_usulan_screen.dart';
import '../data/notifikasi_repository.dart';
import '../models/notifikasi_model.dart';

/// Layar 15: Pusat Notifikasi (Paket 5 - Kevin).
/// Menampilkan daftar pemberitahuan pengguna untuk semua peran (PRD v1.0, FR-08, FR-25).
class NotifikasiScreen extends StatefulWidget {
  final NotifikasiRepository? repository;

  const NotifikasiScreen({super.key, this.repository});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  late final NotifikasiRepository _repository;
  late Future<List<NotifikasiModel>> _notifikasiFuture;
  bool _hanyaBelumDibaca = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? NotifikasiRepository();
    _muatData();
  }

  void _muatData() {
    setState(() {
      _notifikasiFuture = _repository.ambilDaftarNotifikasi();
    });
  }

  Future<void> _tandaiSemuaDibaca() async {
    try {
      await _repository.tandaiSemuaDibaca();
      _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua notifikasi telah ditandai sudah dibaca.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menandai notifikasi: $e')),
        );
      }
    }
  }

  Future<void> _bukaNotifikasi(NotifikasiModel notifikasi) async {
    if (!notifikasi.dibaca) {
      await _repository.tandaiDibaca(notifikasi.id);
      _muatData();
    }

    if (!mounted) return;

    // Jika notifikasi terhubung ke usulan (usulan_masuk, usulan_disetujui, usulan_ditolak),
    // arahkan ke Detail Usulan terkait.
    if (notifikasi.usulanId != null && notifikasi.usulanId!.isNotEmpty) {
      await _bukaDetailUsulan(notifikasi.usulanId!);
      return;
    }

    // Jika notifikasi terhubung ke event, arahkan ke Detail Event.
    // Gunakan context.go (bukan context.push) karena /notifikasi berada di luar
    // StatefulShellRoute sedangkan /event/:id ada di dalam shell.
    if (notifikasi.eventId != null && notifikasi.eventId!.isNotEmpty) {
      context.go(Rute.detailEvent(notifikasi.eventId!));
      return;
    }

    // Cadangan bila usulanId belum terisi pada notifikasi bertipe usulan.
    if (notifikasi.jenis == JenisNotifikasi.usulanBaru) {
      context.go(Rute.usulanMasuk);
    } else if (notifikasi.jenis == JenisNotifikasi.usulanDisetujui ||
        notifikasi.jenis == JenisNotifikasi.usulanDitolak) {
      context.go(Rute.usulanSaya);
    }
  }

  Future<void> _bukaDetailUsulan(String usulanId) async {
    UsulanController? existingController;
    try {
      existingController = Provider.of<UsulanController>(context, listen: false);
    } catch (_) {
      existingController = null;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => existingController != null
            ? DetailUsulanScreen(usulanId: usulanId)
            : ChangeNotifierProvider(
                create: (_) => UsulanController(),
                child: DetailUsulanScreen(usulanId: usulanId),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: Text(
          'Pusat Notifikasi',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.forest,
          ),
        ),
        backgroundColor: AppColors.cardTint,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Tandai semua dibaca',
            icon: const Icon(Icons.done_all, color: AppColors.forest),
            onPressed: _tandaiSemuaDibaca,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Bar (Semua vs Belum Dibaca)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.bone,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: !_hanyaBelumDibaca,
                    onSelected: (val) {
                      if (val) setState(() => _hanyaBelumDibaca = false);
                    },
                    selectedColor: AppColors.forest,
                    backgroundColor: AppColors.cardTint,
                    labelStyle: TextStyle(
                      color: !_hanyaBelumDibaca ? AppColors.bone : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Belum Dibaca'),
                    selected: _hanyaBelumDibaca,
                    onSelected: (val) {
                      if (val) setState(() => _hanyaBelumDibaca = true);
                    },
                    selectedColor: AppColors.forest,
                    backgroundColor: AppColors.cardTint,
                    labelStyle: TextStyle(
                      color: _hanyaBelumDibaca ? AppColors.bone : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Daftar Notifikasi
            Expanded(
              child: RefreshIndicator(
                color: AppColors.forest,
                backgroundColor: AppColors.cardTint,
                onRefresh: () async => _muatData(),
                child: FutureBuilder<List<NotifikasiModel>>(
                  future: _notifikasiFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.forest),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
                              const SizedBox(height: 12),
                              Text(
                                'Gagal memuat notifikasi',
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                snapshot.error.toString(),
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _muatData,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.forest,
                                  foregroundColor: AppColors.bone,
                                ),
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final list = snapshot.data ?? [];
                    final filtered = _hanyaBelumDibaca
                        ? list.where((n) => !n.dibaca).toList()
                        : list;

                    if (filtered.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        thickness: 0.5,
                        color: AppColors.border,
                        indent: 72,
                      ),
                      itemBuilder: (context, index) {
                        final notif = filtered[index];
                        return _buildItemNotifikasi(context, notif);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tampilan Notifikasi Kosong (Frame Stitch S4)
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
              ),
              child: const Icon(
                Icons.notifications_none_outlined,
                size: 54,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _hanyaBelumDibaca
                  ? 'Tidak Ada Notifikasi Baru'
                  : 'Belum Ada Notifikasi',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _hanyaBelumDibaca
                  ? 'Semua pemberitahuan sudah Anda baca.'
                  : 'Pemberitahuan hasil usulan, penunjukan panitia, status foto, dan event akan muncul di sini.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  /// Item Notifikasi Individu
  Widget _buildItemNotifikasi(BuildContext context, NotifikasiModel notif) {
    return InkWell(
      onTap: () => _bukaNotifikasi(notif),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: notif.dibaca
            ? Colors.transparent
            : AppColors.cardTint.withValues(alpha: 0.45),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon Jenis Notifikasi
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: notif.jenis.warna.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: notif.jenis.warna.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                notif.jenis.ikon,
                color: notif.jenis.warna,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Konten Notifikasi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notif.judul,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight:
                                notif.dibaca ? FontWeight.w600 : FontWeight.bold,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notif.waktuRelatif,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.isi,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: notif.dibaca ? AppColors.muted : AppColors.ink,
                      fontSize: 13,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Titik Indikator Belum Dibaca
            if (!notif.dibaca) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.forest,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
