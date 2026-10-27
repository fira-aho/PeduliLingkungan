import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/date_stamp.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/models/peran_pengguna.dart';

/// Ringkasan event yang dibutuhkan Beranda.
// TODO(Paket 3): ganti dengan model Event dan EventRepository begitu tersedia.
class EventBeranda {
  final String id;
  final String judul;
  final String lokasi;
  final DateTime tanggal;
  final String jam;
  final int terdaftar;

  /// Kosong berarti tanpa batas kuota.
  final int? kuota;

  final JenisStatus status;

  const EventBeranda({
    required this.id,
    required this.judul,
    required this.lokasi,
    required this.tanggal,
    required this.jam,
    required this.terdaftar,
    required this.kuota,
    this.status = JenisStatus.akanDatang,
  });

  String get teksPeserta =>
      kuota != null ? '$terdaftar dari $kuota peserta' : '$terdaftar peserta terdaftar';
}

// TODO(Paket 3): data contoh sementara, urut dari yang paling dekat.
List<EventBeranda> _contohEvent() {
  final hariIni = DateUtils.dateOnly(DateTime.now());
  return [
    EventBeranda(
      id: 'contoh-1',
      judul: 'Bersih-bersih Taman Kota',
      lokasi: 'Taman Kota, Jl. Merdeka',
      tanggal: hariIni.add(const Duration(days: 3)),
      jam: '07.00–10.00',
      terdaftar: 12,
      kuota: 30,
    ),
    EventBeranda(
      id: 'contoh-2',
      judul: 'Pungut Sampah Pantai',
      lokasi: 'Pantai Indah, gerbang utama',
      tanggal: hariIni.add(const Duration(days: 7)),
      jam: '06.30–09.30',
      terdaftar: 8,
      kuota: 25,
    ),
    EventBeranda(
      id: 'contoh-3',
      judul: 'Bersih Sungai Bersama Warga',
      lokasi: 'Bantaran sungai RW 05',
      tanggal: hariIni.add(const Duration(days: 14)),
      jam: '07.00–11.00',
      terdaftar: 5,
      kuota: null,
    ),
    EventBeranda(
      id: 'contoh-4',
      judul: 'Aksi Bersih Pasar Pagi',
      lokasi: 'Pasar Pagi, area parkir timur',
      tanggal: hariIni.add(const Duration(days: 21)),
      jam: '05.30–08.00',
      terdaftar: 3,
      kuota: 15,
    ),
  ];
}

// TODO(Fase 5): ganti dengan jumlah notifikasi belum dibaca dari tabel notifikasi (Paket 5).
const _contohBelumDibaca = 2;

/// Layar 4: Beranda (frame 4 untuk Anggota, F1 untuk Pengurus).
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profil = context.watch<AuthController>().profil;
    final pengurus = profil?.peran == PeranPengguna.pengurus;
    final namaDepan = (profil?.namaLengkap.trim().split(RegExp(r'\s+')).first) ?? '';

    final daftarEvent = _contohEvent();
    // Anggota: event pertama tampil di kartu sorotan, sisanya di daftar.
    final terdekat = !pengurus && daftarEvent.isNotEmpty ? daftarEvent.first : null;
    final berikutnya = daftarEvent.skip(terdekat == null ? 0 : 1).take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Header(
            nama: namaDepan,
            pengurus: pengurus,
            belumDibaca: _contohBelumDibaca,
          ),
          const SizedBox(height: 16),
          if (pengurus)
            const _PanelPengurus()
          else if (terdekat != null)
            _KartuEventTerdekat(event: terdekat),
          if (berikutnya.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text('Event berikutnya', style: AppTextStyles.headlineSmall),
                ),
                TextButton(
                  onPressed: () => context.go(Rute.event),
                  style: TextButton.styleFrom(foregroundColor: AppColors.forest),
                  child: Text(
                    'Lihat semua',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.forest,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.forest.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ],
            ),
            for (var i = 0; i < berikutnya.length; i++)
              _BarisEvent(
                event: berikutnya[i],
                garisBawah: i < berikutnya.length - 1,
              ),
          ],
          if (!pengurus) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.push(Rute.ajukanUsulan),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              icon: const Icon(Icons.add_task, size: 20),
              label: const Text('Ajukan Event Baru'),
            ),
            const SizedBox(height: 8),
            Text(
              'Tahu lokasi yang perlu dibersihkan? Usulkan ke pengurus.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Sapaan, lalu lonceng notifikasi (Anggota) atau tag peran (Pengurus).
class _Header extends StatelessWidget {
  final String nama;
  final bool pengurus;
  final int belumDibaca;

  const _Header({
    required this.nama,
    required this.pengurus,
    required this.belumDibaca,
  });

  @override
  Widget build(BuildContext context) {
    final sapaan = Text(
      'Halo, $nama',
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.headlineMedium,
    );

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          // Pengurus: tag peran menempel di belakang nama. Anggota: nama mengisi ruang, lonceng di kanan.
          if (pengurus) Flexible(child: sapaan) else Expanded(child: sapaan),
          if (pengurus) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.cardTint,
                borderRadius: BorderRadius.circular(AppRadius.statusTag),
                border: Border.all(color: AppColors.forest.withValues(alpha: 0.4)),
              ),
              child: Text(
                'PENGURUS',
                style: AppTextStyles.labelStamp.copyWith(
                  color: AppColors.forest,
                  height: 1.4,
                ),
              ),
            ),
          ] else
            _TombolLonceng(belumDibaca: belumDibaca),
        ],
      ),
    );
  }
}

/// Lonceng notifikasi dengan lencana jumlah belum dibaca (khusus Anggota, FR-25).
class _TombolLonceng extends StatelessWidget {
  final int belumDibaca;

  const _TombolLonceng({required this.belumDibaca});

  @override
  Widget build(BuildContext context) {
    final label = belumDibaca > 0 ? 'Notifikasi, $belumDibaca belum dibaca' : 'Notifikasi';

    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          children: [
            Positioned.fill(
              child: IconButton(
                onPressed: () => context.push(Rute.notifikasi),
                color: AppColors.forest,
                icon: const Icon(Icons.notifications_outlined),
              ),
            ),
            if (belumDibaca > 0)
              Positioned(
                top: 6,
                right: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      belumDibaca > 9 ? '9+' : '$belumDibaca',
                      style: AppTextStyles.labelStamp.copyWith(
                        fontSize: 10,
                        color: AppColors.bone,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartu sorotan event terdekat untuk Anggota.
class _KartuEventTerdekat extends StatelessWidget {
  final EventBeranda event;

  const _KartuEventTerdekat({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EVENT TERDEKAT',
            style: AppTextStyles.labelStamp.copyWith(
              color: AppColors.muted,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateStamp(tanggal: event.tanggal, besar: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.judul, style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 18, color: AppColors.forest),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.lokasi,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border.withValues(alpha: 0.2)),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 4,
              children: [
                _Keterangan(ikon: Icons.schedule, teks: event.jam),
                _Keterangan(ikon: Icons.group_outlined, teks: event.teksPeserta),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TombolUtama(
            label: 'Lihat dan Daftar',
            ikonAkhir: Icons.arrow_forward,
            onPressed: () => context.go(Rute.detailEvent(event.id)),
          ),
        ],
      ),
    );
  }
}

class _Keterangan extends StatelessWidget {
  final IconData ikon;
  final String teks;

  const _Keterangan({
    required this.ikon,
    required this.teks,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 16, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(teks, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

/// Panel aksi Pengurus: Buat Event dan pintasan ke Usulan Masuk.
class _PanelPengurus extends StatelessWidget {
  const _PanelPengurus();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          TombolUtama(
            label: 'Buat Event',
            ikonAwal: Icons.add,
            onPressed: () => context.push(Rute.buatEvent),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: AppColors.border.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Material(
            color: AppColors.bone,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
              side: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go(Rute.usulanMasuk),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.cardTint,
                        borderRadius: BorderRadius.circular(AppRadius.statusTag),
                      ),
                      child: const Icon(Icons.inbox_outlined, size: 20, color: AppColors.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Usulan menunggu tinjauan',
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                          ),
                          Text('Lihat usulan dari anggota', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris ringkas di daftar "Event berikutnya".
class _BarisEvent extends StatelessWidget {
  final EventBeranda event;
  final bool garisBawah;

  const _BarisEvent({
    required this.event,
    required this.garisBawah,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go(Rute.detailEvent(event.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: garisBawah
              ? Border(
                  bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.25)),
                )
              : null,
        ),
        child: Row(
          children: [
            DateStamp(tanggal: event.tanggal),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          event.judul,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusTag(jenis: event.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.lokasi,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
