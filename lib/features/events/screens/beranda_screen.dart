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
import '../data/event_repository.dart';
import '../models/event_model.dart';

// TODO(Fase 5): ganti dengan jumlah notifikasi belum dibaca dari tabel notifikasi (Paket 5).
const _contohBelumDibaca = 0;

/// Layar 4: Beranda (frame 4 untuk Anggota, F1 untuk Pengurus).
class BerandaScreen extends StatefulWidget {
  final EventRepository? repository;

  const BerandaScreen({
    super.key,
    this.repository,
  });

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  late final EventRepository _repository;
  List<EventModel> _events = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? EventRepository();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthController>();
      final currentUserId = auth.profil?.id;

      final data = await _repository.getEvents(
        currentUserId: currentUserId,
      );

      if (!mounted) return;
      setState(() {
        _events = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final pengurus = auth.isPengurus; // mencakup Pengurus dan Admin (ERD v3)
    final namaDepan =
        (auth.profil?.namaLengkap.trim().split(RegExp(r'\s+')).first) ?? '';

    // Anggota: event pertama yang akan datang/berlangsung tampil di kartu sorotan, sisanya di daftar.
    final eventAktif = _events.where((e) => !e.dibatalkan).toList();
    final terdekat =
        !pengurus && eventAktif.isNotEmpty ? eventAktif.first : null;
    final berikutnya =
        eventAktif.skip(terdekat == null ? 0 : 1).take(3).toList();

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.forest,
        backgroundColor: AppColors.bone,
        onRefresh: _loadEvents,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Header(
              nama: namaDepan,
              pengurus: pengurus,
              belumDibaca: _contohBelumDibaca,
            ),
            const SizedBox(height: 16),
            if (pengurus) ...[
              const _PanelPengurus(),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text('Kegiatan Terkini',
                        style: AppTextStyles.headlineSmall),
                  ),
                  TextButton(
                    onPressed: () => context.go(Rute.event),
                    style:
                        TextButton.styleFrom(foregroundColor: AppColors.forest),
                    child: Text(
                      'Kelola semua',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.forest,
                        decoration: TextDecoration.underline,
                        decorationColor:
                            AppColors.forest.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ],
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.forest),
                  ),
                )
              else if (_events.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bone,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      'Belum ada kegiatan yang dibuat.',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.muted),
                    ),
                  ),
                )
              else
                for (var i = 0; i < _events.take(4).length; i++)
                  _BarisEvent(
                    event: _events[i],
                    garisBawah: i < _events.take(4).length - 1,
                    onTap: () async {
                      await context.push(Rute.detailEvent(_events[i].id));
                      _loadEvents();
                    },
                  ),
            ] else ...[
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.forest),
                  ),
                )
              else if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.brick.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Text(
                    'Tidak dapat memuat event terdekat: $_errorMessage',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.brick),
                  ),
                )
              else if (terdekat != null) ...[
                _KartuEventTerdekat(
                  event: terdekat,
                  onDaftar: () async {
                    await context.push(Rute.detailEvent(terdekat.id));
                    _loadEvents();
                  },
                ),
                if (berikutnya.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text('Event berikutnya',
                            style: AppTextStyles.headlineSmall),
                      ),
                      TextButton(
                        onPressed: () => context.go(Rute.event),
                        style: TextButton.styleFrom(
                            foregroundColor: AppColors.forest),
                        child: Text(
                          'Lihat semua',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.forest,
                            decoration: TextDecoration.underline,
                            decorationColor:
                                AppColors.forest.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                  for (var i = 0; i < berikutnya.length; i++)
                    _BarisEvent(
                      event: berikutnya[i],
                      garisBawah: i < berikutnya.length - 1,
                      onTap: () async {
                        await context.push(Rute.detailEvent(berikutnya[i].id));
                        _loadEvents();
                      },
                    ),
                ],
              ] else
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.bone,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.eco_outlined,
                          size: 40, color: AppColors.forest),
                      const SizedBox(height: 8),
                      Text(
                        'Belum Ada Event Terdekat',
                        style: AppTextStyles.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jadilah yang pertama mengusulkan kegiatan bersih-bersih!',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.muted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => context.push(Rute.ajukanUsulan),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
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
    final sapaan = nama.isEmpty ? 'Halo!' : 'Halo, $nama!';

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sapaan,
                  style: AppTextStyles.headlineMedium.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 2),
                Text(
                  pengurus
                      ? 'Kelola kegiatan dan tinjau usulan hari ini.'
                      : 'Mari buat lingkungan kita lebih bersih.',
                  style:
                      AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (pengurus) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.cardTint,
                borderRadius: BorderRadius.circular(AppRadius.statusTag),
                border:
                    Border.all(color: AppColors.forest.withValues(alpha: 0.4)),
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
    final label = belumDibaca > 0
        ? 'Notifikasi, $belumDibaca belum dibaca'
        : 'Notifikasi';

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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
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
  final EventModel event;
  final VoidCallback? onDaftar;

  const _KartuEventTerdekat({
    required this.event,
    this.onDaftar,
  });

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
                        const Icon(Icons.location_on_outlined,
                            size: 18, color: AppColors.forest),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.lokasiTeks,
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
                _Keterangan(ikon: Icons.schedule, teks: event.rentangJam),
                _Keterangan(
                    ikon: Icons.group_outlined, teks: event.teksPeserta),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TombolUtama(
            label: 'Lihat dan Daftar',
            ikonAkhir: Icons.arrow_forward,
            onPressed: onDaftar ?? () => context.push(Rute.detailEvent(event.id)),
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
          Container(
              height: 1, color: AppColors.border.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Material(
            color: AppColors.bone,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
              side: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.3)),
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
                        borderRadius:
                            BorderRadius.circular(AppRadius.statusTag),
                      ),
                      child: const Icon(Icons.inbox_outlined,
                          size: 20, color: AppColors.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tinjau Usulan Masuk',
                              style: AppTextStyles.labelLarge),
                          const SizedBox(height: 2),
                          Text(
                            'Periksa proposal dan rencana biaya dari anggota.',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        size: 20, color: AppColors.muted),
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
  final EventModel event;
  final bool garisBawah;
  final VoidCallback? onTap;

  const _BarisEvent({
    required this.event,
    required this.garisBawah,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => context.push(Rute.detailEvent(event.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: garisBawah
              ? Border(
                  bottom: BorderSide(
                      color: AppColors.border.withValues(alpha: 0.25)),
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
                          style: AppTextStyles.titleMedium
                              .copyWith(color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusTag(jenis: event.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.lokasiTeks,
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
