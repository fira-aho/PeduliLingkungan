import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/status_tag.dart';
import '../data/usulan_repository.dart';
import '../models/status_usulan.dart';
import '../models/usulan_event.dart';

/// Layar 12: Status Usulan Saya (Paket 5 - Kevin).
/// Menampilkan riwayat usulan yang pernah diajukan oleh pengguna (Anggota),
/// status usulan (Menunggu, Disetujui, Ditolak), serta alasan penolakan jika ditolak (FR-07).
class UsulanSayaScreen extends StatefulWidget {
  final UsulanRepository? repository;

  const UsulanSayaScreen({super.key, this.repository});

  @override
  State<UsulanSayaScreen> createState() => _UsulanSayaScreenState();
}

class _UsulanSayaScreenState extends State<UsulanSayaScreen> {
  late final UsulanRepository _repository;
  late Future<List<UsulanEvent>> _usulanFuture;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? UsulanRepository();
    _muatData();
  }

  void _muatData() {
    setState(() {
      _usulanFuture = _repository.ambilUsulanSaya();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.forest,
          backgroundColor: AppColors.cardTint,
          onRefresh: () async => _muatData(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header & Tombol Ajukan Usulan
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Usulan Saya',
                        style: AppTextStyles.headlineMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.forest,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await context.push(Rute.ajukanUsulan);
                          _muatData();
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Ajukan Usulan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.forest,
                          side: const BorderSide(color: AppColors.forest, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Konten List Usulan
              FutureBuilder<List<UsulanEvent>>(
                future: _usulanFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.forest),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
                              const SizedBox(height: 12),
                              Text(
                                'Gagal memuat usulan saya',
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
                      ),
                    );
                  }

                  final daftar = snapshot.data ?? [];
                  if (daftar.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(context),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final usulan = daftar[index];
                          return _buildKartuUsulanSaya(context, usulan);
                        },
                        childCount: daftar.length,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tampilan Empty State (Frame Stitch F10b)
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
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
                Icons.add_task_outlined,
                size: 54,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Usulan',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tahu lokasi kotor yang perlu dibersihkan? Ajukan ide kegiatan aksi bersih-bersih lingkungan kepada pengurus.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await context.push(Rute.ajukanUsulan);
                _muatData();
              },
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Ajukan Usulan Sekarang'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forest,
                foregroundColor: AppColors.bone,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kartu Usulan Saya (Frame Stitch Layar 12)
  Widget _buildKartuUsulanSaya(BuildContext context, UsulanEvent usulan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Tag di kiri atas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusTag(jenis: usulan.status.jenisStatus),
                Text(
                  'Diajukan ${usulan.tanggalDiusulkanSingkat}',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Judul Usulan (Newsreader style)
            Text(
              usulan.judul,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 8),

            // Alamat / Lokasi
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.place_outlined, size: 16, color: AppColors.muted),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    usulan.lokasiTeks,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.ink,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Estimasi Biaya
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 15, color: AppColors.muted),
                const SizedBox(width: 6),
                Text(
                  'Estimasi Biaya: ${usulan.totalBiayaFormat} (${usulan.sumberDana.label})',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            // KONDISI DITOLAK: Tampilkan Box Alasan Penolakan
            if (usulan.status == StatusUsulan.ditolak) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.brick.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.brick.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16, color: AppColors.brick),
                        const SizedBox(width: 6),
                        Text(
                          'Alasan Penolakan:',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.brick,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (usulan.alasanPenolakan != null && usulan.alasanPenolakan!.isNotEmpty)
                          ? usulan.alasanPenolakan!
                          : 'Tidak ada alasan penolakan yang disertakan.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.ink,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // KONDISI DISETUJUI: Tombol / Info
            if (usulan.status == StatusUsulan.disetujui) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.introTint.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.forest.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.forest),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Usulan telah disetujui dan event telah diterbitkan!',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.forest,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
