import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Jenis status yang dapat ditampilkan oleh [StatusTag].
/// Status event: akanDatang, berlangsung, selesai, dibatalkan.
/// Status usulan: menunggu, disetujui, ditolak.
enum JenisStatus {
  akanDatang('Akan Datang', Icons.calendar_month_outlined),
  berlangsung('Berlangsung', Icons.schedule),
  selesai('Selesai', Icons.check),
  dibatalkan('Dibatalkan', Icons.cancel_outlined),
  menunggu('Menunggu', Icons.schedule),
  disetujui('Disetujui', Icons.check_circle_outline),
  ditolak('Ditolak', Icons.cancel_outlined);

  final String label;
  final IconData ikon;

  const JenisStatus(this.label, this.ikon);

  /// Tag berlatar forest untuk status yang sedang berjalan atau berhasil.
  /// Status lain memakai tag bergaris tanpa latar.
  bool get terisi => this == berlangsung || this == disetujui;

  /// Warna teks dan ikon untuk tag bergaris.
  Color get warna => switch (this) {
        akanDatang || berlangsung || disetujui => AppColors.forest,
        selesai => AppColors.muted,
        dibatalkan || ditolak => AppColors.brick,
        menunggu => AppColors.ink,
      };

  /// Warna garis tepi. Menunggu memakai warna border netral agar tidak terlihat seperti status final.
  Color get warnaGaris => this == menunggu ? AppColors.border : warna;
}

/// Tag status berbentuk persegi panjang (radius 4, bukan pil).
/// Dipakai di Daftar Event, Detail Event, Daftar Usulan Masuk, dan Usulan Saya.
class StatusTag extends StatelessWidget {
  final JenisStatus jenis;

  const StatusTag({
    super.key,
    required this.jenis,
  });

  @override
  Widget build(BuildContext context) {
    final warnaIsi = jenis.terisi ? AppColors.bone : jenis.warna;

    return Semantics(
      label: 'Status ${jenis.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: jenis.terisi ? AppColors.forest : null,
          borderRadius: BorderRadius.circular(AppRadius.statusTag),
          border: Border.all(
            color: jenis.terisi ? AppColors.forest : jenis.warnaGaris,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(jenis.ikon, size: 13, color: warnaIsi),
            const SizedBox(width: 4),
            Text(
              jenis.label.toUpperCase(),
              style: AppTextStyles.labelStamp.copyWith(
                color: warnaIsi,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
