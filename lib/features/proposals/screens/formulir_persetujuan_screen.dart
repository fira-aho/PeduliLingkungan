import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../data/usulan_controller.dart';
import '../models/date_helper.dart';
import '../models/usulan_event.dart';

/// Screen 14: Formulir Persetujuan Usulan (Akses: Pengurus — FR-24, FR-23, Frame 14, S1 dialog sukses).
class FormulirPersetujuanScreen extends StatefulWidget {
  final UsulanEvent usulan;

  const FormulirPersetujuanScreen({
    super.key,
    required this.usulan,
  });

  @override
  State<FormulirPersetujuanScreen> createState() => _FormulirPersetujuanScreenState();
}

class _FormulirPersetujuanScreenState extends State<FormulirPersetujuanScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _tanggal;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;

  final _kuotaController = TextEditingController();
  final _perlengkapanController = TextEditingController();
  final _catatanController = TextEditingController();

  late RencanaBiayaData _rencana;

  @override
  void initState() {
    super.initState();
    _tanggal = widget.usulan.tanggalDiusulkan;
    _rencana = RencanaBiayaData(
      peralatan: widget.usulan.biayaPeralatan,
      konsumsi: widget.usulan.biayaKonsumsi,
      lainnya: widget.usulan.biayaLainnya,
      sumberDana: widget.usulan.sumberDana,
    );

    // Default jam mulai jam 07:00, jam selesai jam 10:00 pagi
    _jamMulai = const TimeOfDay(hour: 7, minute: 0);
    _jamSelesai = const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    _kuotaController.dispose();
    _perlengkapanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateUtils.dateOnly(DateTime.now());
    final tanggalBersih = DateUtils.dateOnly(_tanggal);
    final firstDate = tanggalBersih.isBefore(sekarang) ? tanggalBersih : sekarang;
    final initialDate = tanggalBersih.isBefore(firstDate) ? firstDate : tanggalBersih;

    final hasil = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: sekarang.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.forest,
              onPrimary: AppColors.bone,
              onSurface: AppColors.ink,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil != null) {
      setState(() {
        _tanggal = DateUtils.dateOnly(hasil);
      });
    }
  }

  Future<void> _pilihJamMulai() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jamMulai ?? const TimeOfDay(hour: 7, minute: 0),
    );
    if (hasil != null) {
      setState(() {
        _jamMulai = hasil;
      });
    }
  }

  Future<void> _pilihJamSelesai() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jamSelesai ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (hasil != null) {
      setState(() {
        _jamSelesai = hasil;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '--:--';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_jamMulai == null || _jamSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jam mulai dan jam selesai wajib diisi.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    final kuotaText = _kuotaController.text.trim();
    final kuota = kuotaText.isNotEmpty ? int.tryParse(kuotaText) : null;

    final controller = context.read<UsulanController>();
    final eventId = await controller.setujuiUsulan(
      usulanId: widget.usulan.id,
      tanggal: _tanggal,
      jamMulai: '${_formatTimeOfDay(_jamMulai)}:00',
      jamSelesai: '${_formatTimeOfDay(_jamSelesai)}:00',
      kuota: kuota,
      perlengkapan: _perlengkapanController.text.trim(),
      biayaPeralatan: _rencana.peralatan,
      biayaKonsumsi: _rencana.konsumsi,
      biayaLainnya: _rencana.lainnya,
      sumberDana: _rencana.sumberDana ?? widget.usulan.sumberDana,
      catatan: _catatanController.text.trim(),
    );

    if (!mounted) return;

    if (eventId != null) {
      _tampilkanDialogSukses(eventId);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Gagal menyetujui usulan.'),
          backgroundColor: AppColors.brick,
        ),
      );
    }
  }

  void _tampilkanDialogSukses(String eventId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: AppColors.cardTint,
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.forest,
                foregroundColor: AppColors.bone,
                child: Icon(Icons.celebration, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                'Usulan Resmi Disetujui!',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.forest,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Event baru telah berhasil diterbitkan dan masuk ke jadwal komunitas. Pengaju usulan telah menerima notifikasi konfirmasi.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog
              Navigator.pop(context, true); // Kembali dan beritahu detail bahwa usulan disetujui
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.bone,
              minimumSize: const Size(double.infinity, 44),
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UsulanController>();

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Formulir Persetujuan Usulan',
          style: AppTextStyles.titleLarge,
        ),
        iconTheme: const IconThemeData(color: AppColors.forest),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.border.withValues(alpha: 0.3),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Ringkasan Usulan
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Menyetujui Usulan:',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.usulan.judul,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            widget.usulan.lokasiTeks,
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Jadwal Pelaksanaan Resmi',
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
              ),
              const SizedBox(height: 12),

              // Tanggal Pelaksanaan
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Pelaksanaan*',
                    prefixIcon: Icon(Icons.calendar_today, color: AppColors.forest),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateHelper.formatLengkap(_tanggal),
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Jam Mulai & Jam Selesai (Wajib)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pilihJamMulai,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Jam Mulai*',
                          prefixIcon: Icon(Icons.access_time, color: AppColors.forest),
                        ),
                        child: Text(
                          _formatTimeOfDay(_jamMulai),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pilihJamSelesai,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Jam Selesai*',
                          prefixIcon: Icon(Icons.access_time_filled, color: AppColors.forest),
                        ),
                        child: Text(
                          _formatTimeOfDay(_jamSelesai),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'Kapasitas & Perlengkapan',
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
              ),
              const SizedBox(height: 12),

              // Kuota Peserta (Opsional, kosong = tanpa batas)
              TextFormField(
                controller: _kuotaController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Kuota Peserta (Opsional)',
                  hintText: 'Kosongkan jika tanpa batasan kuota peserta',
                  prefixIcon: Icon(Icons.people_outline, color: AppColors.forest),
                ),
              ),
              const SizedBox(height: 14),

              // Perlengkapan yang harus dibawa peserta
              TextFormField(
                controller: _perlengkapanController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Perlengkapan Bawaan Peserta (Opsional)',
                  hintText: 'Contoh: Sarung tangan karet, botol minum pribadi, topi...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Penyesuaian Rencana Biaya & Sumber Dana (FR-23) — pakai widget Kevin
              RencanaBiaya.form(
                initialData: _rencana,
                onChanged: (data) {
                  setState(() {
                    _rencana = data;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Catatan untuk Pengaju Usulan
              TextFormField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan Persetujuan untuk Pengaju (Opsional)',
                  hintText: 'Tuliskan apresiasi atau instruksi tambahan untuk pengaju usulan...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Tombol Submit
              FilledButton(
                onPressed: controller.isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.bone,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: controller.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.bone,
                        ),
                      )
                    : const Text(
                        'Setujui dan Terbitkan Event',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
