import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../data/dokumentasi_repository.dart';
import '../models/dokumentasi_model.dart';

/// Layar 13: Upload Dokumentasi Event (Paket 5 - Kevin).
/// Mengunggah foto before-after, menampilkan status persetujuan foto (PRD v1.0, Migrasi 06),
/// dan input estimasi sampah bagi Pengurus/Panitia (FR-13, FR-14).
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
            _sampahController.text = sampah.toStringAsFixed(sampah.truncateToDouble() == sampah ? 0 : 1);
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
                      maxWidth: 1200,
                      imageQuality: 80,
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
                      maxWidth: 1200,
                      imageQuality: 80,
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
                            borderRadius: BorderRadius.circular(10),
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
                        'Foto Dokumentasi Aksi Lingkungan',
                        style: AppTextStyles.headlineSmall.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Unggah bukti foto sebelum dan sesudah kegiatan bersih-bersih untuk memverifikasi dampak nyata aksi lingkungan.',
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
                      const SizedBox(height: 24),

                      // Bagian Estimasi Sampah (Khusus Pengurus / Panitia, FR-14)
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
        borderRadius: BorderRadius.circular(12),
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
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.fieldWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.forest),
                    SizedBox(height: 12),
                    Text('Mengunggah foto...'),
                  ],
                ),
              ),
            )
          else if (foto != null && foto.signedUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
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

            // KONDISI DITOLAK: Warning Banner & Tombol Unggah Ulang
            if (foto.status == StatusFotoDokumentasi.ditolak) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brick.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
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
                          'Foto Ditolak oleh Ketua Event',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.brick,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Alasan: ${foto.alasanPenolakan ?? "Foto kurang jelas / tidak sesuai lokasi kegiatan."}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.ink,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // KONDISI MENUNGGU: Info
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

            // Tombol Ganti Foto / Unggah Ulang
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
            // Belum ada foto: Tombol Pilih & Upload
            InkWell(
              onTap: () => _pilihDanUnggahFoto(jenis),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.fieldWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.border,
                    style: BorderStyle.solid,
                  ),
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

  /// Badge Status Foto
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
        borderRadius: BorderRadius.circular(4),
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
        borderRadius: BorderRadius.circular(12),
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
                borderRadius: BorderRadius.circular(8),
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
