import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../documentation/data/dokumentasi_repository.dart';
import '../../documentation/models/dokumentasi_model.dart';

/// Layar 28: Persetujuan Dokumentasi (Tugas Ketua; cadangan Pengurus/Admin).
///
/// Menampilkan seluruh dokumentasi untuk [eventId] (foto sebelum/sesudah dan laporan
/// tertulis PDF), membuat signed URL untuk bucket privat `dokumentasi`, serta
/// menyediakan aksi Setujui dan Tolak menggunakan RPC `tinjau_foto`.
class PersetujuanDokumentasiScreen extends StatefulWidget {
  final String eventId;
  final DokumentasiRepository? repository;

  const PersetujuanDokumentasiScreen({
    super.key,
    required this.eventId,
    this.repository,
  });

  @override
  State<PersetujuanDokumentasiScreen> createState() =>
      _PersetujuanDokumentasiScreenState();
}

class _PersetujuanDokumentasiScreenState
    extends State<PersetujuanDokumentasiScreen> {
  late final DokumentasiRepository _repository;
  List<DokumentasiModel> _daftarDokumentasi = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _processingId;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? DokumentasiRepository();
    _muatDaftarDokumentasi();
  }

  Future<void> _muatDaftarDokumentasi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final hasil = await _repository.ambilSemuaDokumentasiEvent(widget.eventId);

      if (!mounted) return;
      setState(() {
        _daftarDokumentasi = hasil;
        _isLoading = false;
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat dokumentasi: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _tinjauItem({
    required DokumentasiModel dok,
    required bool setuju,
    String? alasan,
  }) async {
    setState(() {
      _processingId = dok.id;
    });

    try {
      await _repository.tinjauDokumentasi(
        dokumentasiId: dok.id,
        setuju: setuju,
        alasan: alasan,
      );

      if (!mounted) return;
      final labelItem = dok.jenis.isPdf ? 'Laporan tertulis' : 'Foto dokumentasi';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            setuju ? '$labelItem disetujui.' : '$labelItem ditolak.',
          ),
          backgroundColor: setuju ? AppColors.forest : AppColors.brick,
        ),
      );

      await _muatDaftarDokumentasi();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.brick,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses persetujuan: $e'),
          backgroundColor: AppColors.brick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingId = null;
        });
      }
    }
  }

  Future<void> _bukaPdf(String signedUrl) async {
    try {
      final uri = Uri.parse(signedUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Tidak dapat membuka berkas PDF.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.brick,
        ),
      );
    }
  }

  Future<void> _tampilkanDialogTolak(DokumentasiModel dok) async {
    final alasanController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final alasan = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: Text(
          dok.jenis.isPdf ? 'Tolak Laporan Tertulis' : 'Tolak Foto Dokumentasi',
          style: AppTextStyles.headlineSmall.copyWith(color: AppColors.brick),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: alasanController,
            maxLines: 3,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Alasan Penolakan *',
              hintText: dok.jenis.isPdf
                  ? 'Contoh: Format laporan belum lengkap atau berkas sulit dibaca'
                  : 'Contoh: Foto buram atau tidak sesuai lokasi kegiatan',
              alignLabelWithHint: true,
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Alasan penolakan wajib diisi';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(alasanController.text.trim());
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: AppColors.bone,
            ),
            child: Text(dok.jenis.isPdf ? 'Tolak Laporan' : 'Tolak Foto'),
          ),
        ],
      ),
    );

    alasanController.dispose();

    if (alasan != null && alasan.isNotEmpty) {
      await _tinjauItem(
        dok: dok,
        setuju: false,
        alasan: alasan,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: const Text('Persetujuan Dokumentasi'),
        actions: [
          IconButton(
            tooltip: 'Segarkan',
            icon: const Icon(Icons.refresh),
            onPressed: _muatDaftarDokumentasi,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.forest,
        onRefresh: _muatDaftarDokumentasi,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.forest),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 16),
              TombolUtama(
                label: 'Coba Lagi',
                onPressed: _muatDaftarDokumentasi,
              ),
            ],
          ),
        ),
      );
    }

    if (_daftarDokumentasi.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.18),
          const Icon(
            Icons.photo_library_outlined,
            size: 56,
            color: AppColors.muted,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Dokumentasi',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Peserta belum mengunggah foto before-after maupun laporan tertulis untuk event ini.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _daftarDokumentasi.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, idx) => _buildKartuDokumentasi(_daftarDokumentasi[idx]),
    );
  }

  Widget _buildKartuDokumentasi(DokumentasiModel dok) {
    final isProcessing = _processingId == dok.id;
    final waktuTeks =
        DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(dok.dibuatPada);
    final namaPengunggah = dok.namaPengunggah ?? 'Peserta';

    Color statusColor;
    Color statusBg;
    switch (dok.status) {
      case StatusFotoDokumentasi.disetujui:
        statusColor = AppColors.forest;
        statusBg = AppColors.cardTint;
        break;
      case StatusFotoDokumentasi.ditolak:
        statusColor = AppColors.brick;
        statusBg = AppColors.brick.withValues(alpha: 0.1);
        break;
      case StatusFotoDokumentasi.menunggu:
        statusColor = AppColors.terracotta;
        statusBg = AppColors.terracotta.withValues(alpha: 0.12);
        break;
    }

    final String labelJenis = switch (dok.jenis) {
      JenisDokumentasi.sebelum => 'SEBELUM',
      JenisDokumentasi.sesudah => 'SESUDAH',
      JenisDokumentasi.laporan => 'LAPORAN (PDF)',
    };

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bone,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pratinjau Foto atau Kartu PDF (jangan panggil Image.network untuk PDF)
          if (dok.jenis.isPdf)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardTint,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.introTint,
                          borderRadius: BorderRadius.circular(AppRadius.button),
                        ),
                        child: const Icon(
                          Icons.picture_as_pdf,
                          color: AppColors.forest,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Laporan Tertulis (PDF)',
                              style: AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.forest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dok.namaFile,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.muted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: dok.signedUrl != null
                        ? () => _bukaPdf(dok.signedUrl!)
                        : null,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Buka / Unduh PDF'),
                  ),
                ],
              ),
            )
          else
            AspectRatio(
              aspectRatio: 16 / 9,
              child: dok.signedUrl != null
                  ? Image.network(
                      dok.signedUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.cardTint,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                          color: AppColors.muted,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.cardTint,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 40,
                        color: AppColors.muted,
                      ),
                    ),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Jenis Dokumentasi & Lencana Status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardTint,
                        borderRadius: BorderRadius.circular(AppRadius.statusTag),
                      ),
                      child: Text(
                        labelJenis,
                        style: AppTextStyles.labelStamp.copyWith(
                          color: AppColors.forest,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(AppRadius.statusTag),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        dok.status.label,
                        style: AppTextStyles.labelStamp.copyWith(
                          color: statusColor,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Nama Pengunggah & Waktu
                Text(
                  namaPengunggah,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Diunggah pada $waktuTeks',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                ),

                // Catatan penolakan jika ditolak
                if (dok.status == StatusFotoDokumentasi.ditolak &&
                    dok.alasanPenolakan != null &&
                    dok.alasanPenolakan!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.brick.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      border: Border.all(
                        color: AppColors.brick.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'Alasan penolakan: ${dok.alasanPenolakan}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.brick,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                // Tombol Aksi Setujui & Tolak (hanya untuk status menunggu)
                if (dok.status == StatusFotoDokumentasi.menunggu) ...[
                  const SizedBox(height: 14),
                  if (isProcessing)
                    const Center(
                      child: CircularProgressIndicator(color: AppColors.forest),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _tampilkanDialogTolak(dok),
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: AppColors.brick,
                            ),
                            label: const Text('Tolak'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.brick,
                              side: const BorderSide(color: AppColors.brick),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _tinjauItem(
                              dok: dok,
                              setuju: true,
                            ),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Setujui'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.forest,
                              foregroundColor: AppColors.bone,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
