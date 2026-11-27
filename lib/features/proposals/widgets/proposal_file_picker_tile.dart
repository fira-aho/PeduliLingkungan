import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Callback saat file proposal PDF berhasil dipilih
typedef OnProposalSelected = void Function(Uint8List bytes, String fileName, int sizeBytes);

/// Widget pemilih file proposal PDF (Frame 11, S2 Error, S3 File Terpilih).
/// Menggunakan `file_picker` asli dengan filter `.pdf`, `withData: true` (kompatibel Web & Mobile),
/// dan validasi batas ukuran maksimal 5 MB (FR-22).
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
  bool _isPicking = false;

  static const int _maxBytes = 5 * 1024 * 1024; // 5 MB

  Future<void> _pilihFilePdf() async {
    if (_isPicking) return;
    setState(() {
      _isPicking = true;
    });

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (!mounted) return;
      if (files.isEmpty) {
        return;
      }

      final file = files.first;
      final nama = file.name;

      if (!nama.toLowerCase().endsWith('.pdf')) {
        setState(() {
          _errorMessage = 'File harus berformat PDF.';
          _fileName = null;
          _fileSize = null;
        });
        return;
      }

      final diketahuiUkuran = file.lengthSync() ?? await file.length();
      if (diketahuiUkuran != null && diketahuiUkuran > _maxBytes) {
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Ukuran file melebihi batas 5 MB (${(diketahuiUkuran / (1024 * 1024)).toStringAsFixed(1)} MB).';
          _fileName = null;
          _fileSize = null;
        });
        return;
      }

      final bytes = await file.readAsBytes();
      final ukuranBytes = bytes.lengthInBytes;

      if (!mounted) return;
      if (ukuranBytes > _maxBytes) {
        setState(() {
          _errorMessage =
              'Ukuran file melebihi batas 5 MB (${(ukuranBytes / (1024 * 1024)).toStringAsFixed(1)} MB).';
          _fileName = null;
          _fileSize = null;
        });
        return;
      }

      setState(() {
        _fileName = nama;
        _fileSize = ukuranBytes;
        _errorMessage = null;
      });

      widget.onSelected(bytes, nama, ukuranBytes);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memilih file: $e';
        _fileName = null;
        _fileSize = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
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
                    onPressed: _isPicking ? null : _pilihFilePdf,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: Text(_isPicking ? 'Membuka...' : 'Pilih File'),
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
