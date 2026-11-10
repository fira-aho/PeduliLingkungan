import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/auth_repository.dart';
import '../models/pengguna_admin.dart';
import '../models/peran_pengguna.dart';

/// Dialog konfirmasi untuk perubahan peran pengguna (F17a promosi dan F17b penurunan).
class DialogUbahPeran extends StatefulWidget {
  final PenggunaAdmin pengguna;
  final PeranPengguna peranBaru;
  final AuthRepository? repository;

  const DialogUbahPeran({
    super.key,
    required this.pengguna,
    required this.peranBaru,
    this.repository,
  });

  /// Menampilkan dialog konfirmasi ubah peran.
  /// Mengembalikan `true` jika berhasil diubah, atau `false`/`null` jika dibatalkan.
  static Future<bool?> tampilkan(
    BuildContext context, {
    required PenggunaAdmin pengguna,
    required PeranPengguna peranBaru,
    AuthRepository? repository,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DialogUbahPeran(
        pengguna: pengguna,
        peranBaru: peranBaru,
        repository: repository,
      ),
    );
  }

  @override
  State<DialogUbahPeran> createState() => _DialogUbahPeranState();
}

class _DialogUbahPeranState extends State<DialogUbahPeran> {
  bool _memuat = false;
  String? _pesanError;

  bool get _isPromosi => widget.peranBaru == PeranPengguna.pengurus;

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

  Future<void> _konfirmasi() async {
    setState(() {
      _memuat = true;
      _pesanError = null;
    });

    try {
      final repo = widget.repository ?? AuthRepository();
      await repo.ubahPeran(
        userId: widget.pengguna.id,
        peranBaru: widget.peranBaru,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _memuat = false;
          _pesanError = _ambilPesanError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final judul = _isPromosi ? 'Jadikan Pengurus?' : 'Jadikan Anggota?';
    final deskripsi = _isPromosi
        ? 'Akan bisa membuat event serta menyetujui atau menolak usulan.'
        : 'Tidak lagi bisa membuat event atau meninjau usulan.';
    final teksKonfirmasi =
        _isPromosi ? 'Ya, Jadikan Pengurus' : 'Ya, Jadikan Anggota';

    return Dialog(
      backgroundColor: AppColors.bone,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                judul,
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                widget.pengguna.namaLengkap.isNotEmpty
                    ? widget.pengguna.namaLengkap
                    : '(Tanpa nama)',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.pengguna.email,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(
                deskripsi,
                style: AppTextStyles.bodyMedium,
              ),
              if (_pesanError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.brick.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(
                      color: AppColors.brick.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.brick,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _pesanError!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.brick,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _memuat ? null : () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _memuat ? null : _konfirmasi,
                      style: !_isPromosi
                          ? FilledButton.styleFrom(
                              backgroundColor: AppColors.brick,
                              foregroundColor: AppColors.bone,
                              minimumSize: const Size(0, 48),
                            )
                          : FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                      child: _memuat
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.bone,
                              ),
                            )
                          : Text(
                              teksKonfirmasi,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
