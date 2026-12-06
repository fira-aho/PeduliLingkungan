import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/input_alamat_otomatis.dart';
import '../../../core/widgets/pilih_di_peta.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../data/usulan_controller.dart';
import '../models/date_helper.dart';
import '../widgets/proposal_file_picker_tile.dart';

/// Screen 11: Form Ajukan Usulan Event (Akses: Anggota — FR-04, FR-22, FR-23, Frame 11, S2, S3).
class FormAjukanUsulanScreen extends StatefulWidget {
  const FormAjukanUsulanScreen({super.key});

  @override
  State<FormAjukanUsulanScreen> createState() => _FormAjukanUsulanScreenState();
}

class _FormAjukanUsulanScreenState extends State<FormAjukanUsulanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _judulController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _alasanController = TextEditingController();

  LokasiTerpilih _lokasi = const LokasiTerpilih(teks: '');
  String? _errorLokasi;

  DateTime? _tanggalDiusulkan;
  RencanaBiayaData _rencana = const RencanaBiayaData();

  Uint8List? _proposalBytes;
  String? _proposalNamaFile;
  bool _proposalValid = false;
  String? _proposalError;

  @override
  void dispose() {
    _judulController.dispose();
    _lokasiController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hariIni = DateUtils.dateOnly(DateTime.now());
    final initialDate = _tanggalDiusulkan != null && !_tanggalDiusulkan!.isBefore(hariIni)
        ? DateUtils.dateOnly(_tanggalDiusulkan!)
        : hariIni.add(const Duration(days: 7));

    final hasil = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: hariIni,
      lastDate: hariIni.add(const Duration(days: 365)),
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
        _tanggalDiusulkan = DateUtils.dateOnly(hasil);
      });
    }
  }

  Future<void> _submit() async {
    // Validasi lokasi & proposal PDF wajib
    final lokasiKosong = _lokasi.teks.trim().isEmpty;
    if (lokasiKosong) {
      setState(() {
        _errorLokasi = 'Lokasi kegiatan wajib diisi.';
      });
    }

    if (_proposalBytes == null || _proposalNamaFile == null || !_proposalValid) {
      setState(() {
        _proposalError = 'Proposal berformat PDF wajib diunggah.';
      });
    } else {
      setState(() {
        _proposalError = null;
      });
    }

    if (!(_formKey.currentState?.validate() ?? false) || lokasiKosong) {
      return;
    }

    if (_tanggalDiusulkan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal kegiatan yang diusulkan.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    if (_proposalBytes == null || _proposalNamaFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dokumen proposal PDF wajib diunggah.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan masuk terlebih dahulu untuk mengajukan usulan.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    final controller = context.read<UsulanController>();
    final sukses = await controller.ajukanUsulan(
      judul: _judulController.text.trim(),
      lokasiTeks: _lokasi.teks.trim(),
      lat: _lokasi.lat,
      lng: _lokasi.lng,
      tanggalDiusulkan: _tanggalDiusulkan!,
      alasan: _alasanController.text.trim(),
      proposalBytes: _proposalBytes!,
      proposalNamaFile: _proposalNamaFile!,
      biayaPeralatan: _rencana.peralatan,
      biayaKonsumsi: _rencana.konsumsi,
      biayaLainnya: _rencana.lainnya,
      sumberDana: _rencana.sumberDana ?? SumberDana.kasKomunitas,
      userId: user.id,
    );

    if (!mounted) return;

    if (sukses) {
      _tampilkanDialogSukses();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Gagal mengajukan usulan.'),
          backgroundColor: AppColors.brick,
        ),
      );
    }
  }

  void _tampilkanDialogSukses() {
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
                child: Icon(Icons.check, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                'Usulan Berhasil Dikirim!',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.forest,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Usulanmu beserta dokumen proposal dan rencana biaya akan ditinjau oleh pengurus. Kamu akan mendapatkan notifikasi statusnya.',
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
              Navigator.pop(context, true); // Kembali ke layar sebelumnya
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.bone,
              minimumSize: const Size(double.infinity, 44),
            ),
            child: const Text('Kembali'),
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
          'Ajukan Usulan Event',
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
              // Panel Pengantar (introTint)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.introTint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.forest.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.eco, color: AppColors.forest, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Punya ide kegiatan bersih-bersih?',
                            style: AppTextStyles.labelLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.forest,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ajukan usulan kegiatan bersama warga di sekitarmu. Sertakan rencana biaya dan proposal PDF agar pengurus dapat menilai kelayakannya.',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 13,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Judul Kegiatan
              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(
                  labelText: 'Judul Kegiatan / Usulan*',
                  hintText: 'Contoh: Aksi Bersih Sungai Citarum Sektor 5',
                  prefixIcon: Icon(Icons.title, color: AppColors.forest),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul kegiatan wajib diisi.';
                  }
                  if (val.trim().length < 5) {
                    return 'Judul kegiatan minimal 5 karakter.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Lokasi Teks Autocomplete & Koordinat Peta (InputAlamatOtomatis + PilihDiPeta)
              InputAlamatOtomatis(
                controller: _lokasiController,
                label: 'Lokasi / Titik Kumpul*',
                hintTeks: 'Ketik alamat atau pilih titik di peta...',
                errorTeks: _errorLokasi,
                onChanged: (teks) {
                  setState(() {
                    _lokasi = LokasiTerpilih(
                      teks: teks.trim(),
                      lat: _lokasi.lat,
                      lng: _lokasi.lng,
                    );
                    if (teks.trim().isNotEmpty) {
                      _errorLokasi = null;
                    }
                  });
                },
                onAlamatDipilih: (alamat, lat, lng) {
                  setState(() {
                    _lokasi = LokasiTerpilih(
                      teks: alamat.trim(),
                      lat: lat,
                      lng: lng,
                    );
                    _errorLokasi = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              PilihDiPeta(
                awal: _lokasi,
                controller: _lokasiController,
                tampilkanInputTeks: false,
                onBerubah: (lokasi) {
                  setState(() {
                    _lokasi = lokasi;
                    if (lokasi.teks.trim().isNotEmpty) {
                      _errorLokasi = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),

              // Tanggal yang Diusulkan
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal yang Diusulkan*',
                    prefixIcon: Icon(Icons.calendar_today, color: AppColors.forest),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _tanggalDiusulkan == null
                            ? 'Pilih tanggal pelaksanaan'
                            : DateHelper.formatLengkap(_tanggalDiusulkan!),
                        style: TextStyle(
                          color: _tanggalDiusulkan == null ? AppColors.muted : AppColors.ink,
                          fontWeight: _tanggalDiusulkan == null ? FontWeight.normal : FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Alasan / Urgensi Kegiatan
              TextFormField(
                controller: _alasanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alasan / Urgensi Kegiatan*',
                  hintText: 'Jelaskan mengapa lokasi ini perlu dibersihkan dan target pencapaiannya...',
                  alignLabelWithHint: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Alasan kegiatan wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Unggah Proposal PDF (FR-22)
              Text(
                'Lampiran Proposal Kegiatan (Wajib PDF)*',
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.forest),
              ),
              const SizedBox(height: 8),
              ProposalFilePickerTile(
                onSelected: (bytes, name, size) {
                  setState(() {
                    _proposalBytes = bytes;
                    _proposalNamaFile = name;
                    _proposalValid = true;
                    _proposalError = null;
                  });
                },
                onCleared: () {
                  setState(() {
                    _proposalBytes = null;
                    _proposalNamaFile = null;
                    _proposalValid = false;
                  });
                },
              ),
              if (_proposalError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _proposalError!,
                  style: const TextStyle(color: AppColors.brick, fontSize: 12),
                ),
              ],
              const SizedBox(height: 24),

              // Rencana Biaya & Sumber Dana (FR-23) — pakai widget Kevin
              RencanaBiaya.form(
                initialData: _rencana,
                onChanged: (data) {
                  setState(() {
                    _rencana = data;
                  });
                },
              ),
              const SizedBox(height: 32),

              // Tombol Kirim Usulan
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
                        'Kirim Usulan',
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
