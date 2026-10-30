import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Pilihan sumber dana kegiatan (FR-23).
/// Sesuai ERD: 'kas_komunitas', 'sponsor', 'donasi', 'swadaya'.
enum SumberDana {
  kasKomunitas('kas_komunitas', 'Kas komunitas'),
  sponsor('sponsor', 'Sponsor'),
  donasi('donasi', 'Donasi'),
  swadaya('swadaya', 'Swadaya peserta');

  final String kode;
  final String label;

  const SumberDana(this.kode, this.label);

  static SumberDana? fromKode(String? kode) {
    if (kode == null || kode.isEmpty) return null;
    for (final s in SumberDana.values) {
      if (s.kode == kode) return s;
    }
    return null;
  }
}

/// Model data pembawa nilai rencana biaya.
class RencanaBiayaData {
  final int peralatan;
  final int konsumsi;
  final int lainnya;
  final SumberDana? sumberDana;

  const RencanaBiayaData({
    this.peralatan = 0,
    this.konsumsi = 0,
    this.lainnya = 0,
    this.sumberDana,
  });

  /// Total dihitung otomatis dari penjumlahan ketiga kategori (FR-23).
  int get total => peralatan + konsumsi + lainnya;

  RencanaBiayaData copyWith({
    int? peralatan,
    int? konsumsi,
    int? lainnya,
    SumberDana? sumberDana,
  }) {
    return RencanaBiayaData(
      peralatan: peralatan ?? this.peralatan,
      konsumsi: konsumsi ?? this.konsumsi,
      lainnya: lainnya ?? this.lainnya,
      sumberDana: sumberDana ?? this.sumberDana,
    );
  }

  /// Format angka integer ke format mata uang Rupiah (contoh: "Rp 150.000").
  static String formatRupiah(int nominal) {
    if (nominal == 0) return 'Rp 0';
    final isNegatif = nominal < 0;
    final absStr = nominal.abs().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < absStr.length; i++) {
      if (i > 0 && (absStr.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(absStr[i]);
    }

    final hasil = buffer.toString();
    return isNegatif ? '-Rp $hasil' : 'Rp $hasil';
  }
}

/// Komponen bersama Rencana Biaya (Paket 5).
///
/// Memiliki 2 mode:
/// 1. [RencanaBiaya] (atau [RencanaBiaya.form]): mode input/form dengan kolom interaktif,
///    penghitungan total otomatis, dan pemilih sumber dana (layar 8, 11, 14).
/// 2. [RencanaBiaya.ringkasan]: mode baca (read-only) untuk menampilkan rincian dan tag
///    sumber dana (layar 6 dan 10).
class RencanaBiaya extends StatefulWidget {
  final RencanaBiayaData initialData;
  final ValueChanged<RencanaBiayaData>? onChanged;
  final bool readOnly;
  final String? judul;

  const RencanaBiaya({
    super.key,
    this.initialData = const RencanaBiayaData(),
    this.onChanged,
    this.readOnly = false,
    this.judul,
  });

  /// Konstruktor khusus mode form input (editable).
  const factory RencanaBiaya.form({
    Key? key,
    RencanaBiayaData initialData,
    ValueChanged<RencanaBiayaData>? onChanged,
    String? judul,
  }) = _RencanaBiayaForm;

  /// Konstruktor khusus mode baca / ringkasan (read-only).
  const factory RencanaBiaya.ringkasan({
    Key? key,
    required RencanaBiayaData data,
    String? judul,
  }) = _RencanaBiayaRingkasan;

  @override
  State<RencanaBiaya> createState() => _RencanaBiayaState();
}

class _RencanaBiayaForm extends RencanaBiaya {
  const _RencanaBiayaForm({
    super.key,
    super.initialData = const RencanaBiayaData(),
    super.onChanged,
    super.judul,
  }) : super(readOnly: false);
}

class _RencanaBiayaRingkasan extends RencanaBiaya {
  const _RencanaBiayaRingkasan({
    super.key,
    required RencanaBiayaData data,
    super.judul,
  }) : super(initialData: data, readOnly: true);
}

class _RencanaBiayaState extends State<RencanaBiaya> {
  late final TextEditingController _peralatanController;
  late final TextEditingController _konsumsiController;
  late final TextEditingController _lainnyaController;
  late SumberDana? _sumberDana;

  @override
  void initState() {
    super.initState();
    _sumberDana = widget.initialData.sumberDana;
    _peralatanController = TextEditingController(
      text: widget.initialData.peralatan > 0
          ? widget.initialData.peralatan.toString()
          : '',
    );
    _konsumsiController = TextEditingController(
      text: widget.initialData.konsumsi > 0
          ? widget.initialData.konsumsi.toString()
          : '',
    );
    _lainnyaController = TextEditingController(
      text: widget.initialData.lainnya > 0
          ? widget.initialData.lainnya.toString()
          : '',
    );

    if (!widget.readOnly) {
      _peralatanController.addListener(_notifyChanged);
      _konsumsiController.addListener(_notifyChanged);
      _lainnyaController.addListener(_notifyChanged);
    }
  }

  @override
  void didUpdateWidget(covariant RencanaBiaya oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.readOnly && oldWidget.initialData != widget.initialData) {
      _sumberDana = widget.initialData.sumberDana;
    }
  }

  @override
  void dispose() {
    _peralatanController.dispose();
    _konsumsiController.dispose();
    _lainnyaController.dispose();
    super.dispose();
  }

  int _parseNominal(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? 0;
  }

  void _notifyChanged() {
    if (widget.onChanged == null) return;
    final data = RencanaBiayaData(
      peralatan: _parseNominal(_peralatanController.text),
      konsumsi: _parseNominal(_konsumsiController.text),
      lainnya: _parseNominal(_lainnyaController.text),
      sumberDana: _sumberDana,
    );
    widget.onChanged!(data);
    setState(() {});
  }

  void _pilihSumberDana(SumberDana sumber) {
    if (widget.readOnly) return;
    setState(() {
      _sumberDana = (_sumberDana == sumber) ? null : sumber;
    });
    _notifyChanged();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.readOnly) {
      return _buildTampilanRingkasan();
    }
    return _buildTampilanForm();
  }

  // ==========================================
  // MODE BACA / RINGKASAN (Read-Only)
  // ==========================================
  Widget _buildTampilanRingkasan() {
    final data = widget.initialData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.judul ?? 'Rencana biaya',
          style: AppTextStyles.headlineSmall.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardTint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              _buildBarisRingkasan(
                'Peralatan',
                RencanaBiayaData.formatRupiah(data.peralatan),
              ),
              const SizedBox(height: 10),
              _buildBarisRingkasan(
                'Konsumsi',
                RencanaBiayaData.formatRupiah(data.konsumsi),
              ),
              const SizedBox(height: 10),
              _buildBarisRingkasan(
                'Lain-lain',
                RencanaBiayaData.formatRupiah(data.lainnya),
              ),
              const SizedBox(height: 12),
              Divider(
                color: AppColors.border.withValues(alpha: 0.25),
                height: 1,
                thickness: 1,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    RencanaBiayaData.formatRupiah(data.total),
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.forest,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (data.sumberDana != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cardTint,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: AppColors.forest,
                ),
                const SizedBox(width: 6),
                Text(
                  'Sumber dana: ${data.sumberDana!.label}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBarisRingkasan(String label, String nilai) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.muted,
          ),
        ),
        Text(
          nilai,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MODE INPUT / FORM (Editable)
  // ==========================================
  Widget _buildTampilanForm() {
    final peralatan = _parseNominal(_peralatanController.text);
    final konsumsi = _parseNominal(_konsumsiController.text);
    final lainnya = _parseNominal(_lainnyaController.text);
    final total = peralatan + konsumsi + lainnya;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Form
          Text(
            widget.judul ?? 'Rencana Biaya',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.forest,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Estimasi kebutuhan dana kegiatan (dalam rupiah)',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 16),

          // 1. Peralatan
          _buildInputKolom(
            label: 'Peralatan',
            controller: _peralatanController,
            hintText: '0',
          ),
          const SizedBox(height: 12),

          // 2. Konsumsi
          _buildInputKolom(
            label: 'Konsumsi',
            controller: _konsumsiController,
            hintText: '0',
          ),
          const SizedBox(height: 12),

          // 3. Lain-lain
          _buildInputKolom(
            label: 'Lain-lain',
            controller: _lainnyaController,
            hintText: '0',
          ),
          const SizedBox(height: 16),

          // Baris Total Otomatis
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total rencana biaya',
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  RencanaBiayaData.formatRupiah(total),
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.forest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Bagian Sumber Dana
          Text(
            'Sumber dana',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Grid 2 Kolom Pilihan Sumber Dana
          Row(
            children: [
              Expanded(
                child: _buildTombolSumberDana(SumberDana.kasKomunitas),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTombolSumberDana(SumberDana.sponsor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildTombolSumberDana(SumberDana.donasi),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTombolSumberDana(SumberDana.swadaya),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Helper Note
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Hanya pencatatan. Aplikasi tidak memproses pembayaran.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputKolom({
    required String label,
    required TextEditingController controller,
    required String hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.fieldWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.border,
              width: 1,
            ),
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
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.ink,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    hintText: hintText,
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
    );
  }

  Widget _buildTombolSumberDana(SumberDana sumber) {
    final terpilih = _sumberDana == sumber;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _pilihSumberDana(sumber),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 46,
          decoration: BoxDecoration(
            color: terpilih ? AppColors.forest : AppColors.fieldWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: terpilih ? AppColors.forest : AppColors.border,
              width: terpilih ? 1.5 : 1.0,
            ),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (terpilih) ...[
                const Icon(
                  Icons.check,
                  size: 16,
                  color: AppColors.bone,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  sumber.label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: terpilih ? AppColors.bone : AppColors.ink,
                    fontWeight: terpilih ? FontWeight.bold : FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

