import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/input_alamat_otomatis.dart';
import '../../../core/widgets/pemilih_panitia.dart';
import '../../../core/widgets/pilih_di_peta.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/models/peran_pengguna.dart';
import '../data/event_repository.dart';
import '../models/event_model.dart';

/// Screen 8: Form Buat & Edit Event
///
/// Digunakan oleh Pengurus/Admin untuk membuat event baru secara langsung (FR-03)
/// atau memperbarui detail event yang sudah ada (FR-15, FR-23).
/// Sesuai kontrak database terbaru (06_panitia_notifikasi_tugas.sql), pembuatan event
/// dan penetapan panitia wajib mengisi 3 posisi panitia yang berbeda (Ketua, Sekretaris, Bendahara).
class FormEventScreen extends StatefulWidget {
  final EventModel? eventToEdit;
  final EventRepository? repository;

  const FormEventScreen({
    super.key,
    this.eventToEdit,
    this.repository,
  });

  bool get isEditMode => eventToEdit != null;

  @override
  State<FormEventScreen> createState() => _FormEventScreenState();
}

class _FormEventScreenState extends State<FormEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late final EventRepository _repository;

  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _lokasiController;
  late final TextEditingController _kuotaController;
  late final TextEditingController _perlengkapanController;

  late LokasiTerpilih _lokasi;
  String? _errorLokasi;

  late RencanaBiayaData _rencanaBiaya;

  DateTime? _tanggal;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;

  // Pilihan panitia (menggunakan widget bersama tampilkanPemilihPanitia)
  bool _isLoadingPanitia = false;
  String? _errorPanitia;

  String? _selectedKetuaId;
  String? _ketuaLabel;
  String? _selectedSekretarisId;
  String? _sekretarisLabel;
  String? _selectedBendaharaId;
  String? _bendaharaLabel;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _repository = widget.repository ?? EventRepository();

    final ev = widget.eventToEdit;
    _judulController = TextEditingController(text: ev?.judul ?? '');
    _deskripsiController = TextEditingController(text: ev?.deskripsi ?? '');
    _lokasiController = TextEditingController(text: ev?.lokasiTeks ?? '');
    _kuotaController = TextEditingController(
        text: ev?.kuota != null ? ev!.kuota.toString() : '');
    _perlengkapanController =
        TextEditingController(text: ev?.perlengkapan ?? '');

    _lokasi = LokasiTerpilih(
      teks: ev?.lokasiTeks ?? '',
      lat: ev?.lat,
      lng: ev?.lng,
    );

    _rencanaBiaya = RencanaBiayaData(
      peralatan: ev?.biayaPeralatan ?? 0,
      konsumsi: ev?.biayaKonsumsi ?? 0,
      lainnya: ev?.biayaLainnya ?? 0,
      sumberDana: ev != null
          ? (SumberDana.fromKode(ev.sumberDana) ?? SumberDana.swadaya)
          : SumberDana.swadaya,
    );

    if (ev != null) {
      _tanggal = ev.tanggal;
      final mParts = ev.jamMulai.split(':');
      if (mParts.length >= 2) {
        _jamMulai = TimeOfDay(
          hour: int.tryParse(mParts[0]) ?? 8,
          minute: int.tryParse(mParts[1]) ?? 0,
        );
      }
      final sParts = ev.jamSelesai.split(':');
      if (sParts.length >= 2) {
        _jamSelesai = TimeOfDay(
          hour: int.tryParse(sParts[0]) ?? 11,
          minute: int.tryParse(sParts[1]) ?? 0,
        );
      }
      _loadDataPanitiaAwal(ev.id);
    } else {
      _tanggal = DateTime.now().add(const Duration(days: 3));
      _jamMulai = const TimeOfDay(hour: 8, minute: 0);
      _jamSelesai = const TimeOfDay(hour: 11, minute: 0);
    }
  }

  Future<void> _loadDataPanitiaAwal(String eventId) async {
    setState(() {
      _isLoadingPanitia = true;
      _errorPanitia = null;
    });

    try {
      final panitiaList = await _repository.getPanitiaEvent(eventId);
      String? ketuaId;
      String? ketuaLabel;
      String? sekretarisId;
      String? sekretarisLabel;
      String? bendaharaId;
      String? bendaharaLabel;

      for (final p in panitiaList) {
        final roleText = p.role.toLowerCase() == 'pengurus' ? 'Pengurus' : 'Anggota';
        final label = '${p.namaLengkap} ($roleText)';
        final j = p.jabatan.toLowerCase();
        if (j == 'ketua') {
          ketuaId = p.userId;
          ketuaLabel = label;
        } else if (j == 'sekretaris') {
          sekretarisId = p.userId;
          sekretarisLabel = label;
        } else if (j == 'bendahara') {
          bendaharaId = p.userId;
          bendaharaLabel = label;
        }
      }

      if (!mounted) return;
      setState(() {
        _selectedKetuaId = ketuaId;
        _ketuaLabel = ketuaLabel;
        _selectedSekretarisId = sekretarisId;
        _sekretarisLabel = sekretarisLabel;
        _selectedBendaharaId = bendaharaId;
        _bendaharaLabel = bendaharaLabel;
        _isLoadingPanitia = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorPanitia = e.toString();
        _isLoadingPanitia = false;
      });
    }
  }

  Future<void> _pilihPanitia(JabatanPanitia jabatan) async {
    String? currentId;
    switch (jabatan) {
      case JabatanPanitia.ketua:
        currentId = _selectedKetuaId;
        break;
      case JabatanPanitia.sekretaris:
        currentId = _selectedSekretarisId;
        break;
      case JabatanPanitia.bendahara:
        currentId = _selectedBendaharaId;
        break;
    }

    final jabatanLain = <String, JabatanPanitia>{
      if (jabatan != JabatanPanitia.ketua && _selectedKetuaId != null)
        _selectedKetuaId!: JabatanPanitia.ketua,
      if (jabatan != JabatanPanitia.sekretaris && _selectedSekretarisId != null)
        _selectedSekretarisId!: JabatanPanitia.sekretaris,
      if (jabatan != JabatanPanitia.bendahara && _selectedBendaharaId != null)
        _selectedBendaharaId!: JabatanPanitia.bendahara,
    };

    final terpilih = await tampilkanPemilihPanitia(
      context,
      jabatan: jabatan,
      terpilihId: currentId,
      jabatanLain: jabatanLain,
    );

    if (terpilih == null || !mounted) return;

    final peranLabel =
        terpilih.peran == PeranPengguna.pengurus ? 'Pengurus' : 'Anggota';
    final label = '${terpilih.namaLengkap} ($peranLabel)';
    setState(() {
      _errorPanitia = null;
      switch (jabatan) {
        case JabatanPanitia.ketua:
          _selectedKetuaId = terpilih.id;
          _ketuaLabel = label;
          break;
        case JabatanPanitia.sekretaris:
          _selectedSekretarisId = terpilih.id;
          _sekretarisLabel = label;
          break;
        case JabatanPanitia.bendahara:
          _selectedBendaharaId = terpilih.id;
          _bendaharaLabel = label;
          break;
      }
    });
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    _lokasiController.dispose();
    _kuotaController.dispose();
    _perlengkapanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? sekarang.add(const Duration(days: 1)),
      firstDate: sekarang.subtract(const Duration(days: 30)),
      lastDate: sekarang.add(const Duration(days: 365)),
      helpText: 'Pilih Tanggal Pelaksanaan',
    );

    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
      });
    }
  }

  Future<void> _pilihJamMulai() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jamMulai ?? const TimeOfDay(hour: 8, minute: 0),
      helpText: 'Pilih Jam Mulai',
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
      initialTime: _jamSelesai ?? const TimeOfDay(hour: 11, minute: 0),
      helpText: 'Pilih Jam Selesai',
    );

    if (hasil != null) {
      setState(() {
        _jamSelesai = hasil;
      });
    }
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _simpanEvent() async {
    final formValid = _formKey.currentState!.validate();
    final lokasiKosong = _lokasi.teks.trim().isEmpty;

    if (lokasiKosong) {
      setState(() {
        _errorLokasi = 'Lokasi kegiatan wajib diisi';
      });
    }

    if (!formValid || lokasiKosong) {
      return;
    }

    if (_tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal kegiatan wajib dipilih.')),
      );
      return;
    }

    if (_jamMulai == null || _jamSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jam mulai dan jam selesai wajib diisi.')),
      );
      return;
    }

    // Validasi jam selesai > jam mulai
    final menitMulai = _jamMulai!.hour * 60 + _jamMulai!.minute;
    final menitSelesai = _jamSelesai!.hour * 60 + _jamSelesai!.minute;
    if (menitSelesai <= menitMulai) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jam selesai harus lebih lambat daripada jam mulai.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    // Validasi panitia (3 jabatan wajib & 3 orang berbeda)
    if (_selectedKetuaId == null ||
        _selectedSekretarisId == null ||
        _selectedBendaharaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Ketiga jabatan panitia (Ketua, Sekretaris, Bendahara) wajib dipilih.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    if (_selectedKetuaId == _selectedSekretarisId ||
        _selectedKetuaId == _selectedBendaharaId ||
        _selectedSekretarisId == _selectedBendaharaId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Ketua, Sekretaris, dan Bendahara harus diisi oleh 3 orang yang berbeda.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    if (_rencanaBiaya.sumberDana == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sumber dana wajib dipilih.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final userId = auth.profil?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Sesi telah berakhir, silakan masuk lagi.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final kuotaText = _kuotaController.text.trim();
      final kuota = kuotaText.isNotEmpty ? int.tryParse(kuotaText) : null;
      final perlengkapanText = _perlengkapanController.text.trim();
      final sumberDanaKode = _rencanaBiaya.sumberDana!.kode;

      if (widget.isEditMode) {
        final evLama = widget.eventToEdit!;
        final updatedEvent = evLama.copyWith(
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          lokasiTeks: _lokasi.teks.trim(),
          lat: _lokasi.lat,
          lng: _lokasi.lng,
          clearLatLng: _lokasi.lat == null || _lokasi.lng == null,
          tanggal: _tanggal!,
          jamMulai: _formatTime(_jamMulai!),
          jamSelesai: _formatTime(_jamSelesai!),
          kuota: kuota,
          clearKuota: kuota == null,
          perlengkapan: perlengkapanText.isNotEmpty ? perlengkapanText : null,
          clearPerlengkapan: perlengkapanText.isEmpty,
          biayaPeralatan: _rencanaBiaya.peralatan,
          biayaKonsumsi: _rencanaBiaya.konsumsi,
          biayaLainnya: _rencanaBiaya.lainnya,
          sumberDana: sumberDanaKode,
        );

        // 1. Update data event menggunakan toUpdateJson() agar kolom nullable tersimpan null
        await _repository.ubahEvent(updatedEvent);

        // 2. Tetapkan panitia baru/terpilih via RPC
        await _repository.tetapkanPanitia(
          eventId: evLama.id,
          ketuaId: _selectedKetuaId!,
          sekretarisId: _selectedSekretarisId!,
          bendaharaId: _selectedBendaharaId!,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Perubahan event dan susunan panitia berhasil disimpan!'),
            backgroundColor: AppColors.forest,
          ),
        );
      } else {
        final newEvent = EventModel(
          id: '',
          dibuatOleh: userId,
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          lokasiTeks: _lokasi.teks.trim(),
          lat: _lokasi.lat,
          lng: _lokasi.lng,
          tanggal: _tanggal!,
          jamMulai: _formatTime(_jamMulai!),
          jamSelesai: _formatTime(_jamSelesai!),
          kuota: kuota,
          perlengkapan: perlengkapanText.isNotEmpty ? perlengkapanText : null,
          biayaPeralatan: _rencanaBiaya.peralatan,
          biayaKonsumsi: _rencanaBiaya.konsumsi,
          biayaLainnya: _rencanaBiaya.lainnya,
          sumberDana: sumberDanaKode,
          dibuatPada: DateTime.now(),
          diubahPada: DateTime.now(),
        );

        await _repository.buatEvent(
          event: newEvent,
          ketuaId: _selectedKetuaId!,
          sekretarisId: _selectedSekretarisId!,
          bendaharaId: _selectedBendaharaId!,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event baru berhasil diterbitkan beserta panitia!'),
            backgroundColor: AppColors.forest,
          ),
        );
      }

      Navigator.of(context).pop(true);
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
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Ubah Event' : 'Buat Event Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bagian 1: Informasi Utama
              _buildSectionHeader('Informasi Utama Kegiatan'),
              const SizedBox(height: 12),

              TextFormField(
                controller: _judulController,
                decoration: const InputDecoration(
                  labelText: 'Judul Event *',
                  hintText: 'Contoh: Bersih-bersih Sungai Ciliwung',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul event wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Kegiatan *',
                  hintText:
                      'Jelaskan tujuan dan rencana kegiatan bersih-bersih...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Deskripsi kegiatan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Bagian 2: Waktu & Lokasi
              _buildSectionHeader('Waktu & Titik Kumpul'),
              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    const Icon(Icons.calendar_today, color: AppColors.forest),
                title: const Text('Tanggal Pelaksanaan *'),
                subtitle: Text(
                  _tanggal != null
                      ? DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                          .format(_tanggal!)
                      : 'Belum dipilih',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: TextButton(
                  onPressed: _pilihTanggal,
                  child: const Text('Ubah'),
                ),
              ),
              const Divider(),

              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading:
                          const Icon(Icons.schedule, color: AppColors.muted),
                      title: const Text('Jam Mulai *',
                          style: TextStyle(fontSize: 13)),
                      subtitle: Text(
                        _jamMulai != null ? _formatTime(_jamMulai!) : '--:--',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: _pilihJamMulai,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading:
                          const Icon(Icons.schedule, color: AppColors.muted),
                      title: const Text('Jam Selesai *',
                          style: TextStyle(fontSize: 13)),
                      subtitle: Text(
                        _jamSelesai != null
                            ? _formatTime(_jamSelesai!)
                            : '--:--',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: _pilihJamSelesai,
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Alamat otomatis (autocomplete) & pemilih titik di peta (PilihDiPeta)
              InputAlamatOtomatis(
                controller: _lokasiController,
                label: 'Titik Kumpul / Alamat *',
                hintTeks: 'Ketik nama jalan/lokasi atau pilih di peta...',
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
              const SizedBox(height: 24),

              // Bagian 3: Susunan Panitia Event (Widget bersama Pemilih Panitia)
              _buildSectionHeader('Susunan Panitia Event *'),
              const SizedBox(height: 4),
              Text(
                'Wajib diisi oleh 3 orang berbeda dari Anggota atau Pengurus.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 12),

              if (_isLoadingPanitia)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.forest),
                  ),
                )
              else ...[
                if (_errorPanitia != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Gagal memuat susunan panitia: $_errorPanitia',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.brick),
                    ),
                  ),
                _buildPanitiaSelectorTile(
                  jabatan: JabatanPanitia.ketua,
                  ikon: Icons.person_pin,
                  terpilihLabel: _ketuaLabel,
                  onTap: () => _pilihPanitia(JabatanPanitia.ketua),
                ),
                const SizedBox(height: 10),
                _buildPanitiaSelectorTile(
                  jabatan: JabatanPanitia.sekretaris,
                  ikon: Icons.edit_note_outlined,
                  terpilihLabel: _sekretarisLabel,
                  onTap: () => _pilihPanitia(JabatanPanitia.sekretaris),
                ),
                const SizedBox(height: 10),
                _buildPanitiaSelectorTile(
                  jabatan: JabatanPanitia.bendahara,
                  ikon: Icons.account_balance_outlined,
                  terpilihLabel: _bendaharaLabel,
                  onTap: () => _pilihPanitia(JabatanPanitia.bendahara),
                ),
              ],
              const SizedBox(height: 24),

              // Bagian 4: Peserta & Perlengkapan
              _buildSectionHeader('Peserta & Perlengkapan'),
              const SizedBox(height: 12),

              TextFormField(
                controller: _kuotaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kuota Peserta (Opsional)',
                  hintText: 'Biarkan kosong jika tanpa batasan kuota',
                  prefixIcon: Icon(Icons.group_outlined, color: AppColors.muted),
                ),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final n = int.tryParse(val.trim());
                    if (n == null || n <= 0) {
                      return 'Kuota harus berupa angka lebih besar dari 0';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _perlengkapanController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Perlengkapan yang Perlu Dibawa (Opsional)',
                  hintText:
                      'Contoh: Sarung tangan karet, sepatu bot, tumbler pribadi...',
                  prefixIcon:
                      Icon(Icons.backpack_outlined, color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 24),

              // Bagian 5: Rencana Biaya & Sumber Dana (Widget bersama RencanaBiaya.form)
              _buildSectionHeader('Rencana Biaya & Sumber Dana'),
              const SizedBox(height: 12),
              RencanaBiaya.form(
                initialData: _rencanaBiaya,
                onChanged: (data) {
                  setState(() {
                    _rencanaBiaya = data;
                  });
                },
              ),
              const SizedBox(height: 36),

              // Tombol Simpan / Terbitkan
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.forest),
                )
              else
                TombolUtama(
                  label:
                      widget.isEditMode ? 'Simpan Perubahan' : 'Terbitkan Event',
                  ikonAwal: widget.isEditMode ? Icons.check : Icons.publish,
                  onPressed: _simpanEvent,
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanitiaSelectorTile({
    required JabatanPanitia jabatan,
    required IconData ikon,
    required String? terpilihLabel,
    required VoidCallback onTap,
  }) {
    final sudahDipilih = terpilihLabel != null && terpilihLabel.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.input),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bone,
          borderRadius: BorderRadius.circular(AppRadius.input),
          border: Border.all(
            color: sudahDipilih
                ? AppColors.forest.withValues(alpha: 0.6)
                : AppColors.border.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: [
            Icon(
              ikon,
              color: sudahDipilih ? AppColors.forest : AppColors.muted,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${jabatan.label} *',
                    style: AppTextStyles.labelStamp.copyWith(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sudahDipilih
                        ? terpilihLabel
                        : 'Pilih ${jabatan.label.toLowerCase()}...',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: sudahDipilih ? AppColors.ink : AppColors.muted,
                      fontWeight:
                          sudahDipilih ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.headlineSmall.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 4),
        Container(
          width: 36,
          height: 2,
          color: AppColors.forest,
        ),
      ],
    );
  }
}
