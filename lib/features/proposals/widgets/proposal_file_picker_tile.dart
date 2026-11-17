import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Callback saat file proposal PDF berhasil dipilih
typedef OnProposalSelected = void Function(Uint8List bytes, String fileName, int sizeBytes);

/// Widget pemilih file proposal PDF (Frame 11, S2 Error, S3 File Terpilih).
/// Memvalidasi format PDF wajib dan batas ukuran maksimal 5 MB (FR-22).
class ProposalFilePickerTile extends StatefulWidget {
  final OnProposalSelected onSelected;
  final VoidCallback? onCleared;

  const ProposalFilePickerTile({
    super.key,
    required this.onSelected,
    this.onCleared,
  });

  @override
  State<ProposalFilePickerTile> createState() => _ProposalFilePickerTileState();
}

class _ProposalFilePickerTileState extends State<ProposalFilePickerTile> {
  String? _fileName;
  int? _fileSize;
  String? _errorMessage;

  static const int _maxBytes = 5 * 1024 * 1024; // 5 MB

  void _simulasikanPilihPdf({required String nama, required int ukuranBytes}) {
    if (!nama.toLowerCase().endsWith('.pdf')) {
      setState(() {
        _errorMessage = 'File harus berformat PDF.';
        _fileName = null;
        _fileSize = null;
      });
      return;
    }

    if (ukuranBytes > _maxBytes) {
      setState(() {
        _errorMessage = 'Ukuran file melebihi batas 5 MB (${(ukuranBytes / (1024 * 1024)).toStringAsFixed(1)} MB).';
        _fileName = null;
        _fileSize = null;
      });
      return;
    }

    // Buat dummy PDF header bytes untuk pengujian jika memilih sample
    final mockPdfBytes = Uint8List.fromList(
      utf8.encode('%PDF-1.4\n% Peduli Lingkungan Usulan Proposal: $nama\n%%EOF'),
    );

    setState(() {
      _fileName = nama;
      _fileSize = ukuranBytes;
      _errorMessage = null;
    });

    widget.onSelected(mockPdfBytes, nama, ukuranBytes);
  }

  void _showPilihOpsiDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Dokumen Proposal PDF',
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
              ),
              const SizedBox(height: 6),
              Text(
                'Maksimal 5 MB dengan format .pdf resmi kegiatan.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.introTint,
                  child: Icon(Icons.picture_as_pdf, color: AppColors.forest),
                ),
                title: const Text('Proposal_Bersih_Sungai_RT05.pdf'),
                subtitle: const Text('Ukuran: 1.2 MB (Valid)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulasikanPilihPdf(
                    nama: 'Proposal_Bersih_Sungai_RT05.pdf',
                    ukuranBytes: 1250000,
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.introTint,
                  child: Icon(Icons.picture_as_pdf, color: AppColors.forest),
                ),
                title: const Text('Proposal_Aksi_Taman_Kota.pdf'),
                subtitle: const Text('Ukuran: 850 KB (Valid)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulasikanPilihPdf(
                    nama: 'Proposal_Aksi_Taman_Kota.pdf',
                    ukuranBytes: 850000,
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.brick.withValues(alpha: 0.15),
                  child: const Icon(Icons.error_outline, color: AppColors.brick),
                ),
                title: const Text('Uji Kasus Error: File Bukan PDF'),
                subtitle: const Text('Contoh: Gambar_Lokasi.jpg (Akan ditolak)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulasikanPilihPdf(
                    nama: 'Gambar_Lokasi.jpg',
                    ukuranBytes: 500000,
                  );
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.brick.withValues(alpha: 0.15),
                  child: const Icon(Icons.error_outline, color: AppColors.brick),
                ),
                title: const Text('Uji Kasus Error: Ukuran > 5 MB'),
                subtitle: const Text('Contoh: Dokumen_Besar.pdf (7.4 MB - Ditolak)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _simulasikanPilihPdf(
                    nama: 'Dokumen_Besar.pdf',
                    ukuranBytes: 7400000,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearSelection() {
    setState(() {
      _fileName = null;
      _fileSize = null;
      _errorMessage = null;
    });
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasFile = _fileName != null;
    final bool hasError = _errorMessage != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Box Selector
        Container(
          decoration: BoxDecoration(
            color: hasError
                ? AppColors.brick.withValues(alpha: 0.05)
                : (hasFile ? AppColors.introTint.withValues(alpha: 0.5) : AppColors.cardTint),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? AppColors.brick
                  : (hasFile ? AppColors.forest : AppColors.border),
              width: hasError || hasFile ? 1.5 : 0.8,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: hasError
                      ? AppColors.brick.withValues(alpha: 0.15)
                      : (hasFile ? AppColors.forest : AppColors.muted.withValues(alpha: 0.15)),
                  foregroundColor: hasError
                      ? AppColors.brick
                      : (hasFile ? AppColors.bone : AppColors.muted),
                  child: Icon(
                    hasFile ? Icons.picture_as_pdf : Icons.upload_file,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasFile ? _fileName! : 'Unggah Proposal (Wajib PDF)',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: hasError ? AppColors.brick : AppColors.ink,
                          fontWeight: hasFile ? FontWeight.bold : FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasFile
                            ? 'Ukuran: ${(_fileSize! / (1024 * 1024)).toStringAsFixed(2)} MB • Siap dikirim'
                            : 'Format PDF resmi, ukuran maksimal 5 MB',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          color: hasError ? AppColors.brick : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (hasFile)
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.muted),
                    tooltip: 'Hapus pilihan',
                    onPressed: _clearSelection,
                  )
                else
                  OutlinedButton(
                    onPressed: _showPilihOpsiDialog,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text('Pilih File'),
                  ),
              ],
            ),
          ),
        ),

        // Pesan Error (S2)
        if (hasError) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.error_outline, size: 16, color: AppColors.brick),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _errorMessage!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.brick,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
