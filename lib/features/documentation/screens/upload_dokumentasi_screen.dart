import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../data/dokumentasi_repository.dart';
import '../models/dokumentasi_model.dart';

/// Layar 13: Upload Dokumentasi Event (Paket 5 - Kevin & Revisi Laporan Tertulis).
/// Mengunggah foto before-after dan laporan tertulis PDF, menampilkan status persetujuan
/// (PRD v1.0, Migrasi 06 & 07), serta input estimasi sampah bagi Pengurus (FR-13, FR-14).
class UploadDokumentasiScreen extends StatefulWidget {
  final String eventId;
  final String? judulEvent;
  final DokumentasiRepository? repository;

  const UploadDokumentasiScreen({
    super.key,
    required this.eventId,
    this.judulEvent,
    this.repository,
  });

  @override
  State<UploadDokumentasiScreen> createState() => _UploadDokumentasiScreenState();
}

class _UploadDokumentasiScreenState extends State<UploadDokumentasiScreen> {
  late final DokumentasiRepository _repository;
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = true;
  String? _errorMessage;
  Map<JenisDokumentasi, DokumentasiModel> _fotoSaya = {};

  final TextEditingController _sampahController = TextEditingController();
  bool _isSavingSampah = false;
  final Map<JenisDokumentasi, bool> _isUploading = {
    JenisDokumentasi.sebelum: false,
    JenisDokumentasi.sesudah: false,
    JenisDokumentasi.laporan: false,
  };

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? DokumentasiRepository();
    _muatData();
  }

  @override
  void dispose() {
    _sampahController.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final hasilFoto = await _repository.ambilDokumentasiSaya(widget.eventId);
      final sampah = await _repository.ambilEstimasiSampah(widget.eventId);

      if (mounted) {
        setState(() {
          _fotoSaya = hasilFoto;
          if (sampah != null && sampah > 0) {
            _sampahController.text =
                sampah.toStringAsFixed(sampah.truncateToDouble() == sampah ? 0 : 1);
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pilihDanUnggahFoto(JenisDokumentasi jenis) async {
    final XFile? file = await showModalBottomSheet<XFile?>(
      context: context,
      backgroundColor: AppColors.cardTint,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pilih Sumber Foto ${jenis.label}',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined, color: AppColors.forest),
                  title: const Text('Ambil dari Kamera'),
                  onTap: () async {
                    final img = await _picker.pickImage(
                      source: ImageSource.camera,
                    );
                    if (context.mounted) Navigator.pop(context, img);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined, color: AppColors.forest),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () async {
                    final img = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (context.mounted) Navigator.pop(context, img);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (file == null) return;

    try {
      final Uint8List bytes = await file.readAsBytes();
      final ekstensi = DokumentasiRepository.tentukanEkstensi(
        namaFile: file.name,
        mimeType: file.mimeType,
      );

      DokumentasiRepository.validasiFoto(
        bytes: bytes,
        ekstensi: ekstensi,
      );

      if (!mounted) return;
      setState(() => _isUploading[jenis] = true);

      final baru = await _repository.unggahFoto(
        eventId: widget.eventId,
        jenis: jenis,
        bytes: bytes,
        ekstensi: ekstensi,
      );

      if (mounted) {
        setState(() {
          _fotoSaya[jenis] = baru;
          _isUploading[jenis] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${jenis.label} berhasil diunggah!'),
            backgroundColor: AppColors.forest,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading[jenis] = false);
        final pesan = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunggah foto: $pesan'),
            backgroundColor: AppColors.brick,
          ),
        );
      }
    }
  }

  Future<void> _pilihDanUnggahLaporanPdf() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (!mounted || files.isEmpty) return;
      final file = files.first;
      final ekstensi = DokumentasiRepository.tentukanEkstensi(
        namaFile: file.name,
      );

      if (ekstensi != 'pdf') {
        throw Exception('Format berkas tidak didukung. Gunakan file PDF.');
      }

      final diketahuiUkuran = file.lengthSync() ?? await file.length();
      if (diketahuiUkuran != null &&
          diketahuiUkuran > DokumentasiRepository.maxUkuranBerkasBytes) {
        final ukuranMb = (diketahuiUkuran / (1024 * 1024)).toStringAsFixed(1);
        throw Exception(
          'Ukuran berkas PDF terlalu besar ($ukuranMb MB). Maksimal 5 MB.',
        );
      }

      final Uint8List bytes = await file.readAsBytes();
      DokumentasiRepository.validasiPdf(bytes: bytes, ekstensi: ekstensi);

      if (!mounted) return;
      setState(() => _isUploading[JenisDokumentasi.laporan] = true);

      final baru = await _repository.unggahFoto(
        eventId: widget.eventId,
        jenis: JenisDokumentasi.laporan,
        bytes: bytes,
        ekstensi: ekstensi,
      );

      if (mounted) {
        setState(() {
          _fotoSaya[JenisDokumentasi.laporan] = baru;
          _isUploading[JenisDokumentasi.laporan] = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan Tertulis (PDF) berhasil diunggah!'),
            backgroundColor: AppColors.forest,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading[JenisDokumentasi.laporan] = false);
        final pesan = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunggah laporan: $pesan'),
            backgroundColor: AppColors.brick,
          ),
        );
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

  Future<void> _simpanEstimasiSampah() async {
    final text = _sampahController.text.trim();
    final kg = double.tryParse(text);

    if (kg == null || kg < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan angka estimasi sampah yang valid (kg).'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    setState(() => _isSavingSampah = true);
    try {
      await _repository.simpanEstimasiSampah(widget.eventId, kg);
      if (mounted) {
        setState(() => _isSavingSampah = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Estimasi sampah berhasil disimpan!'),
            backgroundColor: AppColors.forest,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSavingSampah = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan estimasi: $e'),
            backgroundColor: AppColors.brick,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController?>();
    final isPengurus = auth?.isPengurus ?? false;

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: Text(
          'Dokumentasi Event',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.forest,
          ),
        ),
        backgroundColor: AppColors.cardTint,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.forest))
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
                        const SizedBox(height: 12),
                        Text(
                          'Gagal memuat dokumentasi',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(_errorMessage!, textAlign: TextAlign.center),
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
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner Judul Event
                      if (widget.judulEvent != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.introTint,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(
                              color: AppColors.forest.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.event, color: AppColors.forest, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.judulEvent!,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.forest,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      Text(
                        'Dokumentasi & Laporan Kegiatan',
                        style: AppTextStyles.headlineSmall.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Unggah bukti foto sebelum-sesudah serta laporan tertulis kegiatan dalam format PDF.',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                      ),
                      const SizedBox(height: 16),

                      // Card 1: Foto Sebelum
                      _buildCardFoto(
                        jenis: JenisDokumentasi.sebelum,
                        foto: _fotoSaya[JenisDokumentasi.sebelum],
                      ),
                      const SizedBox(height: 16),

                      // Card 2: Foto Sesudah
                      _buildCardFoto(
                        jenis: JenisDokumentasi.sesudah,
                        foto: _fotoSaya[JenisDokumentasi.sesudah],
                      ),
                      const SizedBox(height: 16),

                      // Card 3: Laporan Tertulis Kegiatan (PDF)
                      _buildCardLaporanPdf(
                        laporan: _fotoSaya[JenisDokumentasi.laporan],
                      ),
                      const SizedBox(height: 24),

                      // Bagian Estimasi Sampah (Khusus Pengurus, FR-14)
                      if (isPengurus) ...[
                        const Divider(color: AppColors.border, thickness: 1),
                        const SizedBox(height: 16),
                        _buildSectionEstimasiSampah(),
                        const SizedBox(height: 32),
                      ],
                    ],
                  ),
                ),
    );
  }

  /// Card Unggah & Status Foto Sebelum / Sesudah
  Widget _buildCardFoto({
    required JenisDokumentasi jenis,
    required DokumentasiModel? foto,
  }) {
    final bool uploading = _isUploading[jenis] ?? false;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                jenis.label,
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              if (foto != null) _buildStatusBadge(foto.status),
            ],
          ),
          const SizedBox(height: 12),

          // Pratinjau Foto atau Kotak Upload
          if (uploading)
            _buildUploadingBox('Mengunggah foto...')
          else if (foto != null && foto.signedUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: Image.network(
                foto.signedUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 120,
                  color: AppColors.fieldWhite,
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined, size: 40, color: AppColors.muted),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (foto.status == StatusFotoDokumentasi.ditolak)
              _buildRejectionBanner(
                judul: 'Foto Ditolak oleh Ketua Event',
                alasan: foto.alasanPenolakan,
              ),

            if (foto.status == StatusFotoDokumentasi.menunggu) ...[
              Text(
                'Foto sedang dalam antrean peninjauan oleh Ketua Event.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 10),
            ],

            OutlinedButton.icon(
              onPressed: () => _pilihDanUnggahFoto(jenis),
              icon: const Icon(Icons.photo_camera_outlined, size: 16),
              label: Text(
                foto.status == StatusFotoDokumentasi.ditolak
                    ? 'Unggah Ulang Foto'
                    : 'Ganti Foto',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: foto.status == StatusFotoDokumentasi.ditolak
                    ? AppColors.brick
                    : AppColors.forest,
                side: BorderSide(
                  color: foto.status == StatusFotoDokumentasi.ditolak
                      ? AppColors.brick
                      : AppColors.forest,
                ),
              ),
            ),
          ] else ...[
            InkWell(
              onTap: () => _pilihDanUnggahFoto(jenis),
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.fieldWhite,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_outlined, size: 36, color: AppColors.forest),
                    const SizedBox(height: 8),
                    Text(
                      'Ketuk untuk memilih foto',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.forest,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Format JPG, PNG, atau WEBP (maks. 5 MB)',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Card Ketiga: Laporan Tertulis Kegiatan (PDF)
  Widget _buildCardLaporanPdf({required DokumentasiModel? laporan}) {
    final bool uploading = _isUploading[JenisDokumentasi.laporan] ?? false;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Laporan Tertulis Kegiatan (PDF)',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (laporan != null) ...[
                const SizedBox(width: 8),
                _buildStatusBadge(laporan.status),
              ],
            ],
          ),
          const SizedBox(height: 12),

          if (uploading)
            _buildUploadingBox('Mengunggah laporan PDF...')
          else if (laporan != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.fieldWhite,
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.introTint,
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf,
                      color: AppColors.forest,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Berkas Laporan Tertulis',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          laporan.namaFile,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (laporan.status == StatusFotoDokumentasi.ditolak)
              _buildRejectionBanner(
                judul: 'Laporan Ditolak oleh Ketua Event',
                alasan: laporan.alasanPenolakan,
              ),

            if (laporan.status == StatusFotoDokumentasi.menunggu) ...[
              Text(
                'Laporan sedang dalam antrean peninjauan oleh Ketua Event.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 10),
            ],

            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (laporan.signedUrl != null)
                  OutlinedButton.icon(
                    onPressed: () => _bukaPdf(laporan.signedUrl!),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Lihat / Unduh PDF'),
                  ),
                OutlinedButton.icon(
                  onPressed: _pilihDanUnggahLaporanPdf,
                  icon: const Icon(Icons.upload_file_outlined, size: 16),
                  label: Text(
                    laporan.status == StatusFotoDokumentasi.ditolak
                        ? 'Unggah Ulang PDF'
                        : 'Ganti Berkas PDF',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: laporan.status == StatusFotoDokumentasi.ditolak
                        ? AppColors.brick
                        : AppColors.forest,
                    side: BorderSide(
                      color: laporan.status == StatusFotoDokumentasi.ditolak
                          ? AppColors.brick
                          : AppColors.forest,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            InkWell(
              onTap: _pilihDanUnggahLaporanPdf,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.fieldWhite,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.upload_file_outlined, size: 36, color: AppColors.forest),
                    const SizedBox(height: 8),
                    Text(
                      'Ketuk untuk memilih laporan PDF',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.forest,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Format PDF (maks. 5 MB)',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUploadingBox(String pesan) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.fieldWhite,
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.forest),
            const SizedBox(height: 12),
            Text(pesan),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectionBanner({required String judul, String? alasan}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.brick.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(color: AppColors.brick.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.highlight_off, color: AppColors.brick, size: 16),
                const SizedBox(width: 6),
                Text(
                  judul,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.brick,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Alasan: ${alasan ?? "Berkas kurang jelas / tidak sesuai ketentuan."}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.ink,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Badge Status Dokumentasi
  Widget _buildStatusBadge(StatusFotoDokumentasi status) {
    Color warna;
    Color latar;
    IconData ikon;

    switch (status) {
      case StatusFotoDokumentasi.disetujui:
        warna = AppColors.forest;
        latar = AppColors.forest.withValues(alpha: 0.12);
        ikon = Icons.check_circle_outline;
        break;
      case StatusFotoDokumentasi.ditolak:
        warna = AppColors.brick;
        latar = AppColors.brick.withValues(alpha: 0.12);
        ikon = Icons.cancel_outlined;
        break;
      case StatusFotoDokumentasi.menunggu:
        warna = AppColors.terracotta;
        latar = AppColors.terracotta.withValues(alpha: 0.12);
        ikon = Icons.schedule;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: warna),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: AppTextStyles.labelMedium.copyWith(
              color: warna,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Section Estimasi Sampah (FR-14)
  Widget _buildSectionEstimasiSampah() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.delete_sweep_outlined, color: AppColors.forest),
              const SizedBox(width: 8),
              Text(
                'Estimasi Jumlah Sampah (Khusus Pengurus)',
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Catat total perkiraan berat sampah yang berhasil dikumpulkan dalam aksi ini.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sampahController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.fieldWhite,
              labelText: 'Estimasi Berat Sampah',
              suffixText: 'kg',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TombolUtama(
            label: 'Simpan Estimasi Sampah',
            ikonAwal: Icons.save_outlined,
            memuat: _isSavingSampah,
            onPressed: _simpanEstimasiSampah,
          ),
        ],
      ),
    );
  }
}
