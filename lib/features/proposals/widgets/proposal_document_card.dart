import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/usulan_repository.dart';

/// Kartu dokumen proposal di layar Detail Usulan (Frame 10).
/// Menampilkan nama file dan tombol untuk membuka/mengunduh file PDF privat via signed URL.
class ProposalDocumentCard extends StatefulWidget {
  final String proposalPath;
  final String proposalNamaFile;
  final UsulanRepository? repository;

  const ProposalDocumentCard({
    super.key,
    required this.proposalPath,
    required this.proposalNamaFile,
    this.repository,
  });

  @override
  State<ProposalDocumentCard> createState() => _ProposalDocumentCardState();
}

class _ProposalDocumentCardState extends State<ProposalDocumentCard> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _bukaDokumen() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = widget.repository ?? UsulanRepository();
      final url = await repo.dapatkanUrlSignedProposal(widget.proposalPath);
      final uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Tidak dapat membuka tautan dokumen PDF.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal membuka proposal: ${e.toString().replaceFirst("Exception: ", "")}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          backgroundColor: AppColors.brick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.introTint,
                foregroundColor: AppColors.forest,
                radius: 20,
                child: Icon(Icons.picture_as_pdf),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dokumen Proposal',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.proposalNamaFile,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _isLoading ? null : _bukaDokumen,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.forest,
                  foregroundColor: AppColors.bone,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.bone,
                        ),
                      )
                    : const Icon(Icons.open_in_new, size: 16),
                label: const Text('Buka'),
              ),
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.brick,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
