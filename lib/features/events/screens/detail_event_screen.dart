import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/date_stamp.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../../documentation/data/dokumentasi_repository.dart';
import '../../documentation/models/dokumentasi_model.dart';
import '../data/event_repository.dart';
import '../models/event_model.dart';
import '../models/partisipasi_model.dart';
import '../data/pengingat_service.dart';
import 'form_event_screen.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/aturan_akses.dart';

/// Screen 6: Detail Event
///
/// Menampilkan informasi lengkap sebuah event (waktu, lokasi, kuota, rencana biaya,
/// sumber dana, daftar peserta, tombol RSVP, dan edit/batalkan untuk Pengurus).
class DetailEventScreen extends StatefulWidget {
  final String eventId;
  final EventRepository? repository;
  final DokumentasiRepository? dokumentasiRepository;

  const DetailEventScreen({
    super.key,
    required this.eventId,
    this.repository,
    this.dokumentasiRepository,
  });

  @override
  State<DetailEventScreen> createState() => _DetailEventScreenState();
}

class _DetailEventScreenState extends State<DetailEventScreen> {
  late final EventRepository _repository;
  late final DokumentasiRepository _dokumentasiRepository;

  EventModel? _event;
  List<PartisipasiModel> _pesertaList = [];
  List<PanitiaEventModel> _panitiaList = [];
  List<PengumumanEventModel> _pengumumanList = [];
  List<DokumentasiModel> _dokumentasiDisetujui = [];
  bool _isLoading = true;
  bool _isActionLoading = false;
  String? _errorMessage;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? EventRepository();
    _dokumentasiRepository =
        widget.dokumentasiRepository ?? DokumentasiRepository();
    _loadEventDetail();
  }

  Future<void> _loadEventDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthController>();
      final currentUserId = auth.profil?.id;

      final event = await _repository.getEventDetail(
        widget.eventId,
        currentUserId: currentUserId,
      );

      final peserta = await _repository.getPesertaEvent(widget.eventId);
      final panitia = await _repository.getPanitiaEvent(widget.eventId);
      final pengumuman = await _repository.getPengumumanEvent(widget.eventId);
      List<DokumentasiModel> dokumentasiDisetujui = [];
      try {
        dokumentasiDisetujui = await _dokumentasiRepository
            .ambilDokumentasiDisetujui(widget.eventId);
      } catch (_) {
        dokumentasiDisetujui = [];
      }

      if (!mounted) return;
      setState(() {
        _event = event;
        _pesertaList = peserta;
        _panitiaList = panitia;
        _pengumumanList = pengumuman;
        _dokumentasiDisetujui = dokumentasiDisetujui;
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

  Future<void> _rsvpEvent() async {
    final auth = context.read<AuthController>();
    final currentUserId = auth.profil?.id;

    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masuk terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isActionLoading = true;
    });

    try {
      await _repository.rsvpEvent(
        eventId: widget.eventId,
        userId: currentUserId,
      );

      // Jadwalkan pengingat lokal H-1 pada perangkat (FR-12)
      if (_event != null) {
        await PengingatService().jadwalkanPengingatHMin1(_event!);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil mendaftar ke event! Pengingat H-1 aktif.'),
          backgroundColor: AppColors.forest,
        ),
      );

      await _loadEventDetail();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.brick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isActionLoading = false;
        });
      }
    }
  }

  Future<void> _batalRsvpEvent() async {
    final auth = context.read<AuthController>();
    final currentUserId = auth.profil?.id;

    if (currentUserId == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pendaftaran?'),
        content: const Text(
          'Apakah kamu yakin ingin membatalkan keikutsertaanmu pada kegiatan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: AppColors.bone,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    setState(() {
      _isActionLoading = true;
    });

    try {
      await _repository.batalRsvpEvent(
        eventId: widget.eventId,
        userId: currentUserId,
      );

      // Batalkan pengingat lokal H-1 pada perangkat (FR-12)
      await PengingatService().batalkanPengingat(widget.eventId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaranmu telah dibatalkan.')),
      );

      await _loadEventDetail();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.brick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isActionLoading = false;
        });
      }
    }
  }

  Future<void> _batalkanEvent() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Event Ini?'),
        content: const Text(
          'Tindakan ini akan menandai event sebagai "Dibatalkan". Seluruh peserta tidak dapat lagi mendaftar atau mengunggah dokumentasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: AppColors.bone,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Batalkan Event'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    setState(() {
      _isActionLoading = true;
    });

    try {
      await _repository.batalkanEvent(widget.eventId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event berhasil dibatalkan.'),
          backgroundColor: AppColors.brick,
        ),
      );

      await _loadEventDetail();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.brick,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isActionLoading = false;
        });
      }
    }
  }

  Future<void> _bukaUrlEksternal(String url, String pesanGagal) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesanGagal)),
      );
    }
  }

  Future<void> _bukaDiPeta(double lat, double lng) async {
    await _bukaUrlEksternal(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
      'Tidak dapat membuka aplikasi peta.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final currentUserId = auth.profil?.id;
    final isPengurus = auth.isPengurus;
    final isKetua = currentUserId != null &&
        _panitiaList.any(
          (p) => p.jabatan.toLowerCase() == 'ketua' && p.userId == currentUserId,
        );
    final isSekretaris = currentUserId != null &&
        _panitiaList.any(
          (p) =>
              p.jabatan.toLowerCase() == 'sekretaris' &&
              p.userId == currentUserId,
        );
    final isBendahara = currentUserId != null &&
        _panitiaList.any(
          (p) =>
              p.jabatan.toLowerCase() == 'bendahara' &&
              p.userId == currentUserId,
        );
    final isPanitia = isKetua || isSekretaris || isBendahara;
    final bolehTugasKetua = isKetua || isPengurus;
    final bolehTugasSekretaris = isSekretaris || isPengurus;
    final bolehTugasBendahara = isBendahara || isPengurus;
    final adaTugasSaya =
        bolehTugasKetua || bolehTugasSekretaris || bolehTugasBendahara;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Event')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.forest),
        ),
      );
    }

    if (_errorMessage != null || _event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Event')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
                const SizedBox(height: 12),
                Text('Gagal Memuat Event', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  _errorMessage ?? 'Data event tidak ditemukan.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                TombolUtama(label: 'Coba Lagi', onPressed: _loadEventDetail),
              ],
            ),
          ),
        ),
      );
    }

    final event = _event!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Event'),
        actions: [
          if (isPengurus && !event.dibatalkan)
            PopupMenuButton<String>(
              onSelected: (val) async {
                if (val == 'edit') {
                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => FormEventScreen(eventToEdit: event),
                    ),
                  );
                  if (result == true) {
                    _loadEventDetail();
                  }
                } else if (val == 'batal') {
                  _batalkanEvent();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 8),
                      Text('Ubah Event'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'batal',
                  child: Row(
                    children: [
                      Icon(Icons.cancel_outlined, size: 20, color: AppColors.brick),
                      SizedBox(width: 8),
                      Text('Batalkan Event', style: TextStyle(color: AppColors.brick)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status dan Penanda Terdaftar
            Row(
              children: [
                StatusTag(jenis: event.status),
                const Spacer(),
                if (event.isUserTerdaftar)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.cardTint,
                      borderRadius: BorderRadius.circular(AppRadius.statusTag),
                      border: Border.all(color: AppColors.forest.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle, size: 14, color: AppColors.forest),
                        const SizedBox(width: 4),
                        Text(
                          'Kamu Terdaftar',
                          style: AppTextStyles.labelStamp.copyWith(
                            color: AppColors.forest,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Judul Event & Pembuat
            Text(event.judul, style: AppTextStyles.headlineMedium),
            if (event.namaPembuat != null && event.namaPembuat!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Dibuat oleh ${event.namaPembuat}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
            ],
            const SizedBox(height: 20),

            // Banner Dibatalkan jika event dibatalkan
            if (event.dibatalkan) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.brick.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.brick.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cancel, color: AppColors.brick, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Event ini telah dibatalkan oleh Pengurus.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.brick,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Penanda Pengingat Aktif (FR-12)
            if (event.isUserTerdaftar && !event.dibatalkan) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.forest.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined,
                        color: AppColors.forest, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengingat Aktif',
                            style: AppTextStyles.labelStamp.copyWith(
                              color: AppColors.forest,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Kamu akan menerima notifikasi pengingat pada H-1 sebelum kegiatan dimulai.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Kartu Waktu & Titik Kumpul
            _buildSectionCard(
              title: 'Waktu & Lokasi',
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DateStamp(tanggal: event.tanggal, besar: false),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.formatTanggalLengkap,
                              style: AppTextStyles.headlineSmall.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.schedule, size: 16, color: AppColors.muted),
                                const SizedBox(width: 4),
                                Text(event.rentangJam, style: AppTextStyles.bodyMedium),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(height: 1, color: AppColors.border.withValues(alpha: 0.2)),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 20, color: AppColors.forest),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Titik Kumpul / Lokasi',
                              style: AppTextStyles.labelStamp.copyWith(color: AppColors.muted),
                            ),
                            const SizedBox(height: 2),
                            Text(event.lokasiTeks, style: AppTextStyles.bodyMedium),
                            if (event.lat != null && event.lng != null) ...[
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () => _bukaDiPeta(event.lat!, event.lng!),
                                icon: const Icon(Icons.map_outlined, size: 16),
                                label: const Text('Buka di Peta'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  side: const BorderSide(color: AppColors.forest),
                                  foregroundColor: AppColors.forest,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Deskripsi Kegiatan
            if (event.deskripsi.isNotEmpty) ...[
              _buildSectionCard(
                title: 'Deskripsi Kegiatan',
                child: Text(
                  event.deskripsi,
                  style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Perlengkapan yang Perlu Dibawa
            if (event.perlengkapan != null && event.perlengkapan!.trim().isNotEmpty) ...[
              _buildSectionCard(
                title: 'Perlengkapan yang Disarankan',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.backpack_outlined, size: 20, color: AppColors.forest),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        event.perlengkapan!,
                        style: AppTextStyles.bodyMedium.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Susunan Panitia Event (Kontrak Database 06)
            _buildSectionCard(
              title: 'Susunan Panitia',
              child: _panitiaList.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Belum ada data susunan panitia.',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                      ),
                    )
                  : Column(
                      children: [
                        _buildPanitiaRow(
                          jabatan: 'Ketua',
                          panitia: _panitiaList.cast<PanitiaEventModel?>().firstWhere(
                                (p) => p?.jabatan.toLowerCase() == 'ketua',
                                orElse: () => null,
                              ),
                          ikon: Icons.person_pin,
                        ),
                        const SizedBox(height: 8),
                        Divider(height: 1, color: AppColors.border.withValues(alpha: 0.2)),
                        const SizedBox(height: 8),
                        _buildPanitiaRow(
                          jabatan: 'Sekretaris',
                          panitia: _panitiaList.cast<PanitiaEventModel?>().firstWhere(
                                (p) => p?.jabatan.toLowerCase() == 'sekretaris',
                                orElse: () => null,
                              ),
                          ikon: Icons.edit_note_outlined,
                        ),
                        const SizedBox(height: 8),
                        Divider(height: 1, color: AppColors.border.withValues(alpha: 0.2)),
                        const SizedBox(height: 8),
                        _buildPanitiaRow(
                          jabatan: 'Bendahara',
                          panitia: _panitiaList.cast<PanitiaEventModel?>().firstWhere(
                                (p) => p?.jabatan.toLowerCase() == 'bendahara',
                                orElse: () => null,
                              ),
                          ikon: Icons.account_balance_outlined,
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),

            // Kartu Tugas Saya (untuk Ketua, Sekretaris, Bendahara, atau Pengurus/Admin)
            if (adaTugasSaya && !event.dibatalkan) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.forest.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.assignment_ind_outlined,
                            color: AppColors.forest, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'Tugas Saya',
                          style: AppTextStyles.headlineSmall.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isPengurus && !isPanitia
                          ? 'Akses cadangan Pengurus/Admin untuk tugas panitia event ini.'
                          : 'Akses cepat sesuai jabatan panitia yang kamu pegang pada event ini.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    if (bolehTugasKetua) ...[
                      _buildTombolTugas(
                        label: 'Persetujuan Dokumentasi (Ketua)',
                        ikon: Icons.fact_check_outlined,
                        onPressed: () async {
                          final res = await context.push(
                            Rute.persetujuanDokumentasi(event.id),
                          );
                          if (res == true && mounted) {
                            _loadEventDetail();
                          }
                        },
                      ),
                      if (bolehTugasBendahara || bolehTugasSekretaris)
                        const SizedBox(height: 10),
                    ],
                    if (bolehTugasBendahara) ...[
                      _buildTombolTugas(
                        label: event.sudahAdaRealisasi
                            ? 'Ubah Realisasi Biaya (Bendahara)'
                            : 'Isi Realisasi Biaya (Bendahara)',
                        ikon: Icons.receipt_long_outlined,
                        onPressed: () async {
                          final res = await context.push(
                            Rute.realisasiBiaya(event.id),
                          );
                          if (res == true && mounted) {
                            _loadEventDetail();
                          }
                        },
                      ),
                      if (bolehTugasSekretaris) const SizedBox(height: 10),
                    ],
                    if (bolehTugasSekretaris)
                      _buildTombolTugas(
                        label: 'Buat Pengumuman (Sekretaris)',
                        ikon: Icons.campaign_outlined,
                        onPressed: () async {
                          final res = await context.push(
                            Rute.buatPengumuman(event.id),
                          );
                          if (res == true && mounted) {
                            _loadEventDetail();
                          }
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Pengumuman Event (dibuat oleh Sekretaris)
            _buildSectionCard(
              title: 'Pengumuman Event',
              child: _pengumumanList.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.campaign_outlined,
                              size: 20, color: AppColors.muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Belum ada pengumuman dari panitia untuk kegiatan ini.',
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.muted),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _pengumumanList.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 16,
                        color: AppColors.border.withValues(alpha: 0.2),
                      ),
                      itemBuilder: (context, idx) {
                        final p = _pengumumanList[idx];
                        final tanggalTeks = DateFormat('d MMM yyyy, HH:mm', 'id_ID')
                            .format(p.dibuatPada.toLocal());
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.judul,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.isi,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.ink,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${p.namaPenulis ?? 'Sekretaris'} • $tanggalTeks',
                              style: AppTextStyles.labelStamp.copyWith(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),

            // Rencana Biaya & Sumber Dana (FR-23)
            _buildSectionCard(
              title: 'Rencana Biaya & Sumber Dana',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBiayaRow('Biaya Peralatan', event.biayaPeralatan),
                  const SizedBox(height: 6),
                  _buildBiayaRow('Biaya Konsumsi', event.biayaKonsumsi),
                  const SizedBox(height: 6),
                  _buildBiayaRow('Biaya Lainnya', event.biayaLainnya),
                  const SizedBox(height: 10),
                  Container(height: 1, color: AppColors.border.withValues(alpha: 0.3)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Rencana Biaya',
                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _currencyFormat.format(event.totalBiaya),
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppColors.forest,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined,
                          size: 16, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Text(
                        'Sumber Dana: ${event.labelSumberDana}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (event.sudahAdaRealisasi) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bone,
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        border: Border.all(color: AppColors.forest.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Realisasi',
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                _currencyFormat.format(event.totalRealisasi ?? 0),
                                style: AppTextStyles.headlineSmall.copyWith(
                                  color: AppColors.ink,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Builder(builder: (context) {
                            final selisih = event.totalBiaya - (event.totalRealisasi ?? 0);
                            final hemat = selisih >= 0;
                            return Text(
                              hemat
                                  ? 'Hemat ${_currencyFormat.format(selisih)}'
                                  : 'Lebih ${_currencyFormat.format(-selisih)}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: hemat ? AppColors.forest : AppColors.brick,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Titik Masuk Dokumentasi Dampak (FR-13, FR-14)
            if (event.bisaUploadDokumentasi) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.forest.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.photo_library_outlined, color: AppColors.forest, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'Dokumentasi Dampak',
                          style: AppTextStyles.headlineSmall.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.status == JenisStatus.berlangsung
                          ? 'Kegiatan sedang berlangsung! Peserta dan Pengurus dapat mengunggah foto sebelum-sesudah serta laporan tertulis PDF.'
                          : 'Kegiatan telah selesai! Bagikan bukti foto before-after dan laporan tertulis PDF aksi bersih-bersih ini.',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (event.isUserTerdaftar || isPanitia || isPengurus)
                      TombolUtama(
                        label: 'Unggah Dokumentasi',
                        ikonAwal: Icons.cloud_upload_outlined,
                        onPressed: () async {
                          await context.push(
                            Rute.uploadDokumentasi(event.id),
                            extra: event.judul,
                          );
                          if (mounted) {
                            _loadEventDetail();
                          }
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Galeri Foto & Laporan Tertulis yang Disetujui
            if (_dokumentasiDisetujui.isNotEmpty || event.bisaUploadDokumentasi) ...[
              _buildDokumentasiDisetujuiSection(),
              const SizedBox(height: 16),
            ],

            // Daftar Peserta & Kuota (FR-10, FR-11)
            _buildSectionCard(
              title: 'Peserta Kegiatan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(event.teksPeserta, style: AppTextStyles.bodyMedium),
                      if (event.isPenuh)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.brick.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.statusTag),
                          ),
                          child: Text(
                            'KUOTA PENUH',
                            style: AppTextStyles.labelStamp.copyWith(
                              color: AppColors.brick,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_pesertaList.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Belum ada peserta yang mendaftar. Jadilah orang pertama!',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _pesertaList.length,
                      separatorBuilder: (context, index) => const Divider(height: 12),
                      itemBuilder: (context, idx) {
                        final p = _pesertaList[idx];
                        final isSaya = p.userId == auth.profil?.id;
                        return Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: AppColors.cardTint,
                              child: Text(
                                (p.namaUser?.isNotEmpty == true
                                        ? p.namaUser![0]
                                        : 'U')
                                    .toUpperCase(),
                                style: AppTextStyles.labelStamp.copyWith(
                                  color: AppColors.forest,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                p.namaUser ?? 'Pengguna',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: isSaya ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (isSaya)
                              Text(
                                '(Kamu)',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.forest,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Tombol Aksi Utama di Bagian Bawah
            _buildBottomActionButton(context, event, isPengurus),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDokumentasiDisetujuiSection() {
    final fotoList =
        _dokumentasiDisetujui.where((d) => !d.jenis.isPdf).toList();
    final laporanList =
        _dokumentasiDisetujui.where((d) => d.jenis.isPdf).toList();

    return _buildSectionCard(
      title: 'Hasil Dokumentasi & Laporan',
      child: _dokumentasiDisetujui.isEmpty
          ? Text(
              'Belum ada foto atau laporan tertulis yang disetujui untuk kegiatan ini.',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (fotoList.isNotEmpty) ...[
                  Text(
                    'Galeri Foto Sebelum & Sesudah',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 168,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: fotoList.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        final foto = fotoList[idx];
                        return Container(
                          width: 190,
                          decoration: BoxDecoration(
                            color: AppColors.cardTint,
                            borderRadius: BorderRadius.circular(AppRadius.button),
                            border: Border.all(
                              color: AppColors.border.withValues(alpha: 0.35),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: foto.signedUrl != null
                                    ? Image.network(
                                        foto.signedUrl!,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      )
                                    : const Center(
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: AppColors.muted,
                                        ),
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.bone,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.statusTag,
                                        ),
                                      ),
                                      child: Text(
                                        foto.jenis == JenisDokumentasi.sebelum
                                            ? 'SEBELUM'
                                            : 'SESUDAH',
                                        style: AppTextStyles.labelStamp.copyWith(
                                          color: AppColors.forest,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        foto.namaPengunggah ?? 'Peserta',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  if (laporanList.isNotEmpty) const SizedBox(height: 16),
                ],
                if (laporanList.isNotEmpty) ...[
                  Text(
                    'Laporan Tertulis Kegiatan (PDF)',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: laporanList.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final laporan = laporanList[idx];
                      return Material(
                        color: AppColors.cardTint,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          side: BorderSide(
                            color: AppColors.border.withValues(alpha: 0.4),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: laporan.signedUrl != null
                              ? () => _bukaUrlEksternal(
                                    laporan.signedUrl!,
                                    'Tidak dapat membuka berkas laporan PDF.',
                                  )
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.introTint,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.button,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.picture_as_pdf,
                                    color: AppColors.forest,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Laporan Tertulis (PDF)',
                                        style: AppTextStyles.bodyMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Oleh ${laporan.namaPengunggah ?? 'Panitia/Peserta'} • ${laporan.namaFile}',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.open_in_new,
                                  size: 18,
                                  color: AppColors.forest,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildTombolTugas({
    required String label,
    required IconData ikon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(ikon, size: 18, color: AppColors.forest),
        label: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(color: AppColors.forest),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.bone,
          side: const BorderSide(color: AppColors.forest),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bone,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.headlineSmall.copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildBiayaRow(String label, int biaya) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.ink)),
        Text(_currencyFormat.format(biaya), style: AppTextStyles.bodyMedium),
      ],
    );
  }

  Widget _buildPanitiaRow({
    required String jabatan,
    required PanitiaEventModel? panitia,
    required IconData ikon,
  }) {
    return Row(
      children: [
        Icon(ikon, size: 20, color: AppColors.forest),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              jabatan,
              style: AppTextStyles.labelStamp.copyWith(
                color: AppColors.muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              panitia != null
                  ? '${panitia.namaLengkap} (${panitia.role == 'pengurus' ? 'Pengurus' : 'Anggota'})'
                  : 'Belum ditentukan',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: panitia != null ? AppColors.ink : AppColors.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomActionButton(
    BuildContext context,
    EventModel event,
    bool isPengurus,
  ) {
    if (_isActionLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.forest),
      );
    }

    if (event.dibatalkan) {
      return const SizedBox.shrink();
    }

    // Aksi untuk Anggota
    if (!isPengurus) {
      if (event.isUserTerdaftar) {
        return OutlinedButton.icon(
          onPressed: _batalRsvpEvent,
          icon: const Icon(Icons.person_remove_outlined, color: AppColors.brick),
          label: const Text('Batalkan Pendaftaran'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: AppColors.brick),
            foregroundColor: AppColors.brick,
          ),
        );
      } else {
        final canRegister = event.bisaDaftar;
        return TombolUtama(
          label: event.isPenuh
              ? 'Kuota Penuh'
              : event.status != JenisStatus.akanDatang
                  ? 'Pendaftaran Ditutup'
                  : 'Daftar Kegiatan (RSVP)',
          ikonAwal: Icons.how_to_reg_outlined,
          onPressed: canRegister ? _rsvpEvent : null,
        );
      }
    }

    // Aksi untuk Pengurus / Admin
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _batalkanEvent,
            icon: const Icon(Icons.cancel_outlined, color: AppColors.brick),
            label: const Text('Batalkan'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: AppColors.brick),
              foregroundColor: AppColors.brick,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TombolUtama(
            label: 'Ubah Event',
            ikonAwal: Icons.edit_outlined,
            onPressed: () async {
              final result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => FormEventScreen(eventToEdit: event),
                ),
              );
              if (result == true) {
                _loadEventDetail();
              }
            },
          ),
        ),
      ],
    );
  }
}
