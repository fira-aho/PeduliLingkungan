import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Nada warna [DateStamp], disesuaikan dengan status event.
enum NadaDateStamp {
  /// Akan Datang dan Berlangsung: garis dan teks forest di atas latar bone.
  aktif,

  /// Selesai: garis dan teks abu-abu di atas latar cardTint.
  redup,

  /// Dibatalkan: garis dan teks brick di atas latar cardTint, sedikit transparan.
  dibatalkan,
}

/// Stempel tanggal persegi, motif identitas Tanah & Daun.
/// Tanggal di atas, garis pemisah tipis, lalu singkatan bulan di bawah.
class DateStamp extends StatelessWidget {
  final DateTime tanggal;

  /// Ukuran besar (64 x 64) untuk kartu sorotan di Beranda.
  /// Bawaan (50 x 52) untuk baris daftar event.
  final bool besar;

  final NadaDateStamp nada;

  const DateStamp({
    super.key,
    required this.tanggal,
    this.besar = false,
    this.nada = NadaDateStamp.aktif,
  });

  static const List<String> _bulanSingkat = [
    'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN',
    'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES',
  ];

  static const List<String> _bulanLengkap = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final warna = switch (nada) {
      NadaDateStamp.aktif => AppColors.forest,
      NadaDateStamp.redup => AppColors.muted,
      NadaDateStamp.dibatalkan => AppColors.brick,
    };
    final warnaGaris = nada == NadaDateStamp.redup ? AppColors.border : warna;
    final gayaTanggal = besar ? AppTextStyles.headlineSmall : AppTextStyles.titleMedium;

    final stempel = Container(
      width: besar ? 64 : 50,
      height: besar ? 64 : 52,
      decoration: BoxDecoration(
        color: nada == NadaDateStamp.aktif ? AppColors.bone : AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
        border: Border.all(color: warnaGaris, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            tanggal.day.toString().padLeft(2, '0'),
            style: gayaTanggal.copyWith(
              fontWeight: FontWeight.w700,
              color: warna,
              height: 1.0,
            ),
          ),
          Container(
            height: 1,
            margin: EdgeInsets.symmetric(vertical: besar ? 4 : 2),
            color: warnaGaris,
          ),
          Text(
            _bulanSingkat[tanggal.month - 1],
            style: AppTextStyles.labelStamp.copyWith(
              color: warna,
              height: 1.0,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: '${tanggal.day} ${_bulanLengkap[tanggal.month - 1]} ${tanggal.year}',
      excludeSemantics: true,
      child: nada == NadaDateStamp.dibatalkan
          ? Opacity(opacity: 0.8, child: stempel)
          : stempel,
    );
  }
}
