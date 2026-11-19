import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/date_stamp.dart';
import '../../../core/widgets/lonceng_notifikasi.dart';
import '../../../core/widgets/pratinjau_peta.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../data/event_repository.dart';
import '../models/event_model.dart';

/// Layar 4: Beranda (frame 4 untuk Anggota, F1 untuk Pengurus dan Admin).
/// Setiap kartu event punya "Lihat detail" yang membuka Panel Ringkasan Event di tempat (F18, FR-37).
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

  /// Dinaikkan saat Beranda ditarik untuk dimuat ulang, supaya lencana lonceng ikut dihitung ulang.
  int _versiLonceng = 0;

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
        onRefresh: () async {
          setState(() => _versiLonceng++);
          await _loadEvents();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Header(
              nama: namaDepan,
              pengurus: pengurus,
              admin: auth.isAdmin,
              lonceng: LoncengNotifikasi(key: ValueKey(_versiLonceng)),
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
                    repository: _repository,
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
                  repository: _repository,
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
                      repository: _repository,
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

/// Sapaan, tag peran (Pengurus dan Admin), dan lonceng notifikasi untuk semua peran.
class _Header extends StatelessWidget {
  final String nama;
  final bool pengurus;
  final bool admin;
  final Widget lonceng;

  const _Header({
    required this.nama,
    required this.pengurus,
    required this.admin,
    required this.lonceng,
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
                admin ? 'ADMIN' : 'PENGURUS',
                style: AppTextStyles.labelStamp.copyWith(
                  color: AppColors.forest,
                  height: 1.4,
                ),
              ),
            ),
          ],
          // Lonceng untuk semua peran (PRD v1.0): Pengurus juga menerima notifikasi usulan masuk.
          lonceng,
        ],
      ),
    );
  }
}

/// Kartu sorotan event terdekat untuk Anggota. "Lihat detail" membuka Panel Ringkasan Event (F18).
class _KartuEventTerdekat extends StatefulWidget {
  final EventModel event;
  final EventRepository repository;
  final VoidCallback? onDaftar;

  const _KartuEventTerdekat({
    required this.event,
    required this.repository,
    this.onDaftar,
  });

  @override
  State<_KartuEventTerdekat> createState() => _KartuEventTerdekatState();
}

class _KartuEventTerdekatState extends State<_KartuEventTerdekat> {
  bool _terbuka = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final onDaftar = widget.onDaftar;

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
          if (_terbuka)
            _PanelRingkasanEvent(event: event, repository: widget.repository)
          else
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
          Center(
            child: _TautanDetail(
              terbuka: _terbuka,
              onTap: () => setState(() => _terbuka = !_terbuka),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tautan "Lihat detail" (panah ke bawah) atau "Tutup detail" (panah ke atas).
class _TautanDetail extends StatelessWidget {
  final bool terbuka;
  final VoidCallback onTap;

  const _TautanDetail({
    required this.terbuka,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.statusTag),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                terbuka ? 'Tutup detail' : 'Lihat detail',
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.forest),
              ),
              const SizedBox(width: 2),
              Icon(
                terbuka ? Icons.expand_less : Icons.expand_more,
                size: 20,
                color: AppColors.forest,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel Ringkasan Event (F18, FR-37): deskripsi, jam, kuota, panitia, peta mini,
/// dan tombol Buka di Google Maps. Panitia dimuat dari `panitia_event` saat panel dibuka.
class _PanelRingkasanEvent extends StatefulWidget {
  final EventModel event;
  final EventRepository repository;

  const _PanelRingkasanEvent({
    required this.event,
    required this.repository,
  });

  @override
  State<_PanelRingkasanEvent> createState() => _PanelRingkasanEventState();
}

class _PanelRingkasanEventState extends State<_PanelRingkasanEvent> {
  static const _urutanJabatan = ['ketua', 'sekretaris', 'bendahara'];

  late final Future<List<PanitiaEventModel>> _panitia =
      widget.repository.getPanitiaEvent(widget.event.id);

  String get _teksKuota {
    final e = widget.event;
    return e.kuota != null
        ? 'Kuota: ${e.jumlahPeserta} / ${e.kuota} relawan'
        : 'Kuota: tanpa batas (${e.jumlahPeserta} relawan terdaftar)';
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final garis = BorderSide(color: AppColors.border.withValues(alpha: 0.2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (event.deskripsi.trim().isNotEmpty) ...[
          Text(event.deskripsi, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(border: Border(top: garis)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BarisInfo(ikon: Icons.schedule, teks: event.rentangJam),
              const SizedBox(height: 8),
              _BarisInfo(ikon: Icons.group_outlined, teks: _teksKuota),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(border: Border(top: garis)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PANITIA EVENT',
                style: AppTextStyles.labelStamp.copyWith(
                  color: AppColors.muted,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              FutureBuilder<List<PanitiaEventModel>>(
                future: _panitia,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return Text('Memuat panitia...', style: AppTextStyles.bodySmall);
                  }
                  if (snapshot.hasError) {
                    return Text('Panitia belum dapat dimuat.', style: AppTextStyles.bodySmall);
                  }
                  final daftar = [...?snapshot.data]..sort((a, b) =>
                      _urutanJabatan.indexOf(a.jabatan.toLowerCase())
                          .compareTo(_urutanJabatan.indexOf(b.jabatan.toLowerCase())));
                  if (daftar.isEmpty) {
                    return Text('Panitia belum ditetapkan.', style: AppTextStyles.bodySmall);
                  }
                  return Column(
                    children: [
                      for (final p in daftar)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Text('${p.labelJabatan}:', style: AppTextStyles.bodySmall),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  p.namaLengkap,
                                  textAlign: TextAlign.right,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PratinjauPeta(lat: event.lat, lng: event.lng, lokasi: event.lokasiTeks),
      ],
    );
  }
}

class _BarisInfo extends StatelessWidget {
  final IconData ikon;
  final String teks;

  const _BarisInfo({
    required this.ikon,
    required this.teks,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, size: 18, color: AppColors.forest),
        const SizedBox(width: 8),
        Expanded(child: Text(teks, style: AppTextStyles.bodyMedium)),
      ],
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

/// Satu baris ringkas di daftar event. Ketuk baris untuk membuka Detail Event,
/// atau "Lihat detail" untuk membuka Panel Ringkasan Event di tempat (F18).
class _BarisEvent extends StatefulWidget {
  final EventModel event;
  final EventRepository repository;
  final bool garisBawah;
  final VoidCallback? onTap;

  const _BarisEvent({
    required this.event,
    required this.repository,
    required this.garisBawah,
    this.onTap,
  });

  @override
  State<_BarisEvent> createState() => _BarisEventState();
}

class _BarisEventState extends State<_BarisEvent> {
  bool _terbuka = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return Container(
      decoration: BoxDecoration(
        border: widget.garisBawah
            ? Border(
                bottom: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.25)),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: widget.onTap ?? () => context.push(Rute.detailEvent(event.id)),
            child: Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
          ),
          // Tautan sejajar dengan judul (lebar stempel 50 + jarak 14).
          Padding(
            padding: const EdgeInsets.only(left: 60),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _TautanDetail(
                terbuka: _terbuka,
                onTap: () => setState(() => _terbuka = !_terbuka),
              ),
            ),
          ),
          if (_terbuka)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardTint,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
              ),
              child: _PanelRingkasanEvent(event: event, repository: widget.repository),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }
}
