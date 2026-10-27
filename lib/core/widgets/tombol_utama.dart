import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Tombol aksi utama (terracotta, selebar layar). Aturan tema: hanya satu per layar.
/// Gaya dasar (warna, tinggi 52, radius 8, font) diambil dari filledButtonTheme di AppTheme.
class TombolUtama extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Ikon sebelum label, contoh: Icons.add pada "Buat Event".
  final IconData? ikonAwal;

  /// Ikon setelah label, contoh: Icons.arrow_forward pada "Lihat dan Daftar".
  final IconData? ikonAkhir;

  /// Saat true, tombol tidak bisa ditekan dan menampilkan indikator memuat.
  /// Jika [onPressed] null tanpa memuat, tombol tampil nonaktif (latar cardTint, teks muted).
  final bool memuat;

  const TombolUtama({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikonAwal,
    this.ikonAkhir,
    this.memuat = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: memuat ? null : onPressed,
        // Saat memuat, latar tetap terracotta supaya indikator bone tetap terlihat.
        style: memuat
            ? FilledButton.styleFrom(
                disabledBackgroundColor: AppColors.terracotta.withValues(alpha: 0.7),
                disabledForegroundColor: AppColors.bone,
              )
            : FilledButton.styleFrom(
                disabledBackgroundColor: AppColors.cardTint,
                disabledForegroundColor: AppColors.muted,
              ).copyWith(
                side: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? BorderSide(color: AppColors.border.withValues(alpha: 0.4))
                      : null,
                ),
              ),
        child: memuat
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.bone,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ikonAwal != null) ...[
                    Icon(ikonAwal, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                  if (ikonAkhir != null) ...[
                    const SizedBox(width: 8),
                    Icon(ikonAkhir, size: 18),
                  ],
                ],
              ),
      ),
    );
  }
}
