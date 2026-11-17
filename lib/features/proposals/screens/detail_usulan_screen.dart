import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../../../core/widgets/status_tag.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/models/peran_pengguna.dart';
import '../data/usulan_controller.dart';
import '../models/status_usulan.dart';
import '../models/usulan_event.dart';
import '../widgets/dialog_tolak_usulan.dart';
import '../widgets/proposal_document_card.dart';
import 'formulir_persetujuan_screen.dart';

/// Screen 10: Detail Usulan (Akses: Pengurus & Pengaju — FR-05, FR-06, FR-22, Frame 10, F4 sheet tolak).
class DetailUsulanScreen extends StatefulWidget {
  final String usulanId;

  const DetailUsulanScreen({
    super.key,
    required this.usulanId,
  });

  @override
  State<DetailUsulanScreen> createState() => _DetailUsulanScreenState();
}

class _DetailUsulanScreenState extends State<DetailUsulanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsulanController>().muatDetailUsulan(widget.usulanId);
    });
  }

  Future<void> _handleTolak(UsulanEvent usulan) async {
    final alasan = await DialogTolakUsulan.show(context, judulUsulan: usulan.judul);
    if (alasan == null || !mounted) return;

    final controller = context.read<UsulanController>();
    final sukses = await controller.tolakUsulan(
      usulanId: usulan.id,
      alasan: alasan,
    );

    if (!mounted) return;
    if (sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usulan berhasil ditolak.'),
          backgroundColor: AppColors.brick,
        ),
      );
    } else if (controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage!),
          backgroundColor: AppColors.brick,
        ),
      );
    }
  }

  Future<void> _handleBukaPersetujuan(UsulanEvent usulan) async {
    final disetujui = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulirPersetujuanScreen(usulan: usulan),
      ),
    );

    if (disetujui == true && mounted) {
      context.read<UsulanController>().muatDetailUsulan(widget.usulanId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UsulanController>();
    final authController = context.watch<AuthController>();
    final isPengurus = authController.profil?.peran == PeranPengguna.pengurus;
    final usulan = controller.selectedUsulan;

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Detail Usulan',
          style: AppTextStyles.titleLarge,
        ),
        iconTheme: const IconThemeData(color: AppColors.forest),
        actions: [
          IconButton(
            tooltip: 'Segarkan',
            icon: const Icon(Icons.refresh, color: AppColors.forest),
            onPressed: () => controller.muatDetailUsulan(widget.usulanId),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.border.withValues(alpha: 0.3),
            height: 1,
          ),
        ),
      ),
      body: _buildContent(controller, usulan, isPengurus),
      bottomNavigationBar: (usulan != null && usulan.status == StatusUsulan.menunggu && isPengurus)
          ? _buildBottomActionButtons(usulan, controller)
          : null,
    );
  }

  Widget _buildContent(UsulanController controller, UsulanEvent? usulan, bool isPengurus) {
    if (controller.isLoading && usulan == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.forest));
    }

    if (usulan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
              const SizedBox(height: 12),
              Text(
                controller.errorMessage ?? 'Usulan tidak ditemukan',
                style: AppTextStyles.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => controller.muatDetailUsulan(widget.usulanId),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Status (Ditolak / Disetujui)
          if (usulan.status == StatusUsulan.ditolak) ...[
            _buildStatusBanner(
              color: AppColors.brick,
              icon: Icons.cancel,
              title: 'Usulan Ditolak',
              description: usulan.alasanPenolakan != null && usulan.alasanPenolakan!.isNotEmpty
                  ? 'Alasan penolakan: "${usulan.alasanPenolakan}"'
                  : 'Usulan ini telah ditolak oleh pengurus.',
            ),
            const SizedBox(height: 16),
          ] else if (usulan.status == StatusUsulan.disetujui) ...[
            _buildStatusBanner(
              color: AppColors.forest,
              icon: Icons.check_circle,
              title: 'Usulan Disetujui',
              description: usulan.catatanPersetujuan != null && usulan.catatanPersetujuan!.isNotEmpty
                  ? 'Catatan pengurus: "${usulan.catatanPersetujuan}"'
                  : 'Event untuk usulan ini telah resmi diterbitkan.',
            ),
            const SizedBox(height: 16),
          ],

          // Judul & Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  usulan.judul,
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.forest,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              StatusTag(jenis: usulan.status.jenisStatus),
            ],
          ),
          const SizedBox(height: 8),

          // Pengaju info
          if (usulan.pengajuNama != null) ...[
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: AppColors.muted),
                const SizedBox(width: 6),
                Text(
                  'Diajukan oleh ${usulan.pengajuNama}',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Tanggal Pelaksanaan yang Diusulkan & Lokasi
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardTint,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.event, color: AppColors.forest, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanggal yang Diusulkan',
                            style: AppTextStyles.labelMedium.copyWith(fontSize: 12),
                          ),
                          Text(
                            usulan.tanggalDiusulkanFormat,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: AppColors.border, height: 1, thickness: 0.4),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: AppColors.terracotta, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lokasi / Titik Kumpul',
                            style: AppTextStyles.labelMedium.copyWith(fontSize: 12),
                          ),
                          Text(
                            usulan.lokasiTeks,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Alasan / Urgensi Kegiatan
          Text(
            'Alasan & Urgensi Kegiatan',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardTint.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 0.4),
            ),
            child: Text(
              usulan.alasan,
              style: AppTextStyles.bodyMedium.copyWith(height: 1.6),
            ),
          ),
          const SizedBox(height: 20),

          // Dokumen Proposal PDF
          Text(
            'Lampiran Proposal (PDF)',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
          ),
          const SizedBox(height: 8),
          ProposalDocumentCard(
            proposalPath: usulan.proposalPath,
            proposalNamaFile: usulan.proposalNamaFile,
          ),
          const SizedBox(height: 20),

          // Rencana Biaya & Sumber Dana (Read Only) — pakai widget Kevin
          RencanaBiaya.ringkasan(
            data: RencanaBiayaData(
              peralatan: usulan.biayaPeralatan,
              konsumsi: usulan.biayaKonsumsi,
              lainnya: usulan.biayaLainnya,
              sumberDana: usulan.sumberDana,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildStatusBanner({
    required Color color,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.ink,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionButtons(UsulanEvent usulan, UsulanController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.cardTint,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Tombol Tolak
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: controller.isLoading ? null : () => _handleTolak(usulan),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brick,
                  side: const BorderSide(color: AppColors.brick, width: 1.2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Tolak'),
              ),
            ),
            const SizedBox(width: 12),
            // Tombol Setujui
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: controller.isLoading ? null : () => _handleBukaPersetujuan(usulan),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.bone,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Setujui Usulan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
