import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../data/event_repository.dart';
import '../models/event_model.dart';

/// Layar 29: Realisasi Biaya (Tugas Bendahara)
///
/// Menampilkan perbandingan rencana biaya vs realisasi pengeluaran riil event
/// untuk kategori Peralatan, Konsumsi, dan Lain-lain beserta selisih (Hemat/Lebih).
/// Menggunakan RPC `simpan_realisasi_biaya` (Migrasi 06).
class RealisasiBiayaScreen extends StatefulWidget {
  final String eventId;
  final EventRepository? repository;

  const RealisasiBiayaScreen({
    super.key,
    required this.eventId,
    this.repository,
  });

  @override
  State<RealisasiBiayaScreen> createState() => _RealisasiBiayaScreenState();
}

class _RealisasiBiayaScreenState extends State<RealisasiBiayaScreen> {
  late final EventRepository _repository;

  EventModel? _event;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  final TextEditingController _peralatanController = TextEditingController();
  final TextEditingController _konsumsiController = TextEditingController();
  final TextEditingController _lainnyaController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? EventRepository();
    _loadEventDetail();
  }

  @override
  void dispose() {
    _peralatanController.dispose();
    _konsumsiController.dispose();
    _lainnyaController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _loadEventDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final event = await _repository.getEventDetail(widget.eventId);
      if (!mounted) return;

      // Isi nilai awal dari realisasi yang sudah ada atau default 0
      _peralatanController.text = (event.realisasiPeralatan ?? 0).toString();
      _konsumsiController.text = (event.realisasiKonsumsi ?? 0).toString();
      _lainnyaController.text = (event.realisasiLainnya ?? 0).toString();
      _catatanController.text = event.realisasiCatatan ?? '';

      setState(() {
        _event = event;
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

  int _parseNominal(String text) {
    final clean = text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(clean) ?? 0;
  }

  int get _totalRealisasi {
    final peralatan = _parseNominal(_peralatanController.text);
    final konsumsi = _parseNominal(_konsumsiController.text);
    final lainnya = _parseNominal(_lainnyaController.text);
    return peralatan + konsumsi + lainnya;
  }

  bool get _sudahDimulai {
    if (_event == null) return false;
    final now = DateTime.now();
    final parts = _event!.jamMulai.split(':');
    final jam = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final menit = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final mulai = DateTime(
      _event!.tanggal.year,
      _event!.tanggal.month,
      _event!.tanggal.day,
      jam,
      menit,
    );
    return !now.isBefore(mulai);
  }

  Future<void> _simpan() async {
    if (_event == null) return;

    if (!_sudahDimulai) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Realisasi biaya baru bisa diisi setelah event dimulai.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final peralatan = _parseNominal(_peralatanController.text);
      final konsumsi = _parseNominal(_konsumsiController.text);
      final lainnya = _parseNominal(_lainnyaController.text);
      final catatan = _catatanController.text.trim();

      await _repository.simpanRealisasiBiaya(
        eventId: widget.eventId,
        peralatan: peralatan,
        konsumsi: konsumsi,
        lainnya: lainnya,
        catatan: catatan.isEmpty ? null : catatan,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Realisasi biaya berhasil disimpan!'),
          backgroundColor: AppColors.forest,
        ),
      );
      context.pop(true);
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
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: TextButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back, size: 20, color: AppColors.ink),
          label: Text(
            'Kembali',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.ink,
            ),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        leadingWidth: 100,
        centerTitle: true,
        title: Text(
          'Realisasi Biaya',
          style: AppTextStyles.headlineSmall.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.border.withValues(alpha: 0.3),
            height: 1,
          ),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: _event == null
          ? null
          : _buildBottomBar(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.forest),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat data event',
                style: AppTextStyles.headlineSmall.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              TombolUtama(
                label: 'Coba Lagi',
                ikonAwal: Icons.refresh,
                onPressed: _loadEventDetail,
              ),
            ],
          ),
        ),
      );
    }

    final event = _event!;
    final totalRencana = event.totalBiaya;
    final totalReal = _totalRealisasi;
    final selisih = totalRencana - totalReal;
    final hemat = selisih >= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardTint,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.judul,
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.bone.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(AppRadius.statusTag),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    'Sumber dana: ${event.labelSumberDana}',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.ink,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Peringatan jika event belum dimulai
          if (!_sudahDimulai) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.terracotta.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.input),
                border: Border.all(
                  color: AppColors.terracotta.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 20,
                    color: AppColors.terracotta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Realisasi biaya baru dapat disimpan setelah kegiatan dimulai (${event.rentangJam}).',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Kategori 1: Peralatan
          _buildKategoriCard(
            kategori: 'Peralatan',
            rencanaBiaya: event.biayaPeralatan,
            labelInput: 'Realisasi Peralatan (Rp)',
            controller: _peralatanController,
          ),
          const SizedBox(height: 12),

          // Kategori 2: Konsumsi
          _buildKategoriCard(
            kategori: 'Konsumsi',
            rencanaBiaya: event.biayaKonsumsi,
            labelInput: 'Realisasi Konsumsi (Rp)',
            controller: _konsumsiController,
          ),
          const SizedBox(height: 12),

          // Kategori 3: Lain-lain
          _buildKategoriCard(
            kategori: 'Lain-lain',
            rencanaBiaya: event.biayaLainnya,
            labelInput: 'Realisasi Lain-lain (Rp)',
            controller: _lainnyaController,
          ),
          const SizedBox(height: 16),

          // Summary Comparison Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardTint,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: AppColors.forest,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Rencana',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    Text(
                      RencanaBiayaData.formatRupiah(totalRencana),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Realisasi',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      RencanaBiayaData.formatRupiah(totalReal),
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selisih',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      hemat
                          ? 'Hemat ${RencanaBiayaData.formatRupiah(selisih)}'
                          : 'Lebih ${RencanaBiayaData.formatRupiah(-selisih)}',
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: hemat ? AppColors.forest : AppColors.brick,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Catatan Realisasi
          Text(
            'Catatan realisasi (opsional)',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _catatanController,
            maxLines: 3,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
            decoration: InputDecoration(
              hintText: 'Catatan penggunaan dana atau keterangan selisih...',
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.muted.withValues(alpha: 0.6),
              ),
              filled: true,
              fillColor: AppColors.fieldWhite,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
                borderSide: const BorderSide(color: AppColors.forest, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriCard({
    required String kategori,
    required int rencanaBiaya,
    required String labelInput,
    required TextEditingController controller,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                kategori,
                style: AppTextStyles.headlineSmall.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              Text(
                'Rencana biaya: ${RencanaBiayaData.formatRupiah(rencanaBiaya)}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            labelInput,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.fieldWhite,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Rp',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) {
                      setState(() {});
                    },
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 4,
                      ),
                      hintText: '0',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.muted.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bone,
        border: Border(
          top: BorderSide(
            color: AppColors.border.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: TombolUtama(
          label: 'Simpan Realisasi Biaya',
          ikonAwal: Icons.check,
          memuat: _isSaving,
          onPressed: _simpan,
        ),
      ),
    );
  }
}
