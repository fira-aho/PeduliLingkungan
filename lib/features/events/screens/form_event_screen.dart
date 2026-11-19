import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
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
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _kuotaController;
  late final TextEditingController _perlengkapanController;
  late final TextEditingController _biayaPeralatanController;
  late final TextEditingController _biayaKonsumsiController;
  late final TextEditingController _biayaLainnyaController;

  DateTime? _tanggal;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  SumberDanaEvent _sumberDana = SumberDanaEvent.swadaya;

  // Calon panitia & pilihan panitia
  List<CalonPanitiaModel> _daftarCalonPanitia = [];
  bool _isLoadingCalonPanitia = true;
  String? _errorCalonPanitia;

  String? _selectedKetuaId;
  String? _selectedSekretarisId;
  String? _selectedBendaharaId;

  bool _isLoading = false;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _repository = widget.repository ?? EventRepository();

    final ev = widget.eventToEdit;
    _judulController = TextEditingController(text: ev?.judul ?? '');
    _deskripsiController = TextEditingController(text: ev?.deskripsi ?? '');
    _lokasiController = TextEditingController(text: ev?.lokasiTeks ?? '');
    _latController =
        TextEditingController(text: ev?.lat != null ? ev!.lat.toString() : '');
    _lngController =
        TextEditingController(text: ev?.lng != null ? ev!.lng.toString() : '');
    _kuotaController = TextEditingController(
        text: ev?.kuota != null ? ev!.kuota.toString() : '');
    _perlengkapanController =
        TextEditingController(text: ev?.perlengkapan ?? '');
    _biayaPeralatanController = TextEditingController(
      text: ev != null && ev.biayaPeralatan > 0
          ? ev.biayaPeralatan.toString()
          : '0',
    );
    _biayaKonsumsiController = TextEditingController(
      text: ev != null && ev.biayaKonsumsi > 0
          ? ev.biayaKonsumsi.toString()
          : '0',
    );
    _biayaLainnyaController = TextEditingController(
      text: ev != null && ev.biayaLainnya > 0
          ? ev.biayaLainnya.toString()
          : '0',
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
      _sumberDana = SumberDanaEvent.fromString(ev.sumberDana);
    } else {
      _tanggal = DateTime.now().add(const Duration(days: 3));
      _jamMulai = const TimeOfDay(hour: 8, minute: 0);
      _jamSelesai = const TimeOfDay(hour: 11, minute: 0);
    }

    _loadDataPanitia();
  }

  Future<void> _loadDataPanitia() async {
    try {
      final calon = await _repository.getCalonPanitia();

      String? ketuaId;
      String? sekretarisId;
      String? bendaharaId;

      if (widget.isEditMode && widget.eventToEdit != null) {
        final panitiaList =
            await _repository.getPanitiaEvent(widget.eventToEdit!.id);
        for (final p in panitiaList) {
          final j = p.jabatan.toLowerCase();
          if (j == 'ketua') {
            ketuaId = p.userId;
          } else if (j == 'sekretaris') {
            sekretarisId = p.userId;
          } else if (j == 'bendahara') {
            bendaharaId = p.userId;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _daftarCalonPanitia = calon;
        _selectedKetuaId = ketuaId;
        _selectedSekretarisId = sekretarisId;
        _selectedBendaharaId = bendaharaId;
        _isLoadingCalonPanitia = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCalonPanitia = e.toString();
        _isLoadingCalonPanitia = false;
      });
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    _lokasiController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _kuotaController.dispose();
    _perlengkapanController.dispose();
    _biayaPeralatanController.dispose();
    _biayaKonsumsiController.dispose();
    _biayaLainnyaController.dispose();
    super.dispose();
  }

  int get _totalBiaya {
    final peralatan = int.tryParse(_biayaPeralatanController.text.trim()) ?? 0;
    final konsumsi = int.tryParse(_biayaKonsumsiController.text.trim()) ?? 0;
    final lainnya = int.tryParse(_biayaLainnyaController.text.trim()) ?? 0;
    return peralatan + konsumsi + lainnya;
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
    if (!_formKey.currentState!.validate()) {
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

    // Validasi panitia
    if (_selectedKetuaId == null ||
        _selectedSekretarisId == null ||
        _selectedBendaharaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketiga jabatan panitia (Ketua, Sekretaris, Bendahara) wajib dipilih.'),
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
          content: Text('Ketua, Sekretaris, dan Bendahara harus diisi oleh 3 orang yang berbeda.'),
          backgroundColor: AppColors.brick,
        ),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final userId = auth.profil?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi telah berakhir, silakan masuk lagi.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final kuotaText = _kuotaController.text.trim();
      final kuota = kuotaText.isNotEmpty ? int.tryParse(kuotaText) : null;

      final latText = _latController.text.trim();
      final lat = latText.isNotEmpty ? double.tryParse(latText) : null;

      final lngText = _lngController.text.trim();
      final lng = lngText.isNotEmpty ? double.tryParse(lngText) : null;

      final biayaPeralatan =
          int.tryParse(_biayaPeralatanController.text.trim()) ?? 0;
      final biayaKonsumsi =
          int.tryParse(_biayaKonsumsiController.text.trim()) ?? 0;
      final biayaLainnya =
          int.tryParse(_biayaLainnyaController.text.trim()) ?? 0;

      if (widget.isEditMode) {
        final evLama = widget.eventToEdit!;
        final updatedEvent = evLama.copyWith(
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          lokasiTeks: _lokasiController.text.trim(),
          lat: lat,
          lng: lng,
          tanggal: _tanggal!,
          jamMulai: _formatTime(_jamMulai!),
          jamSelesai: _formatTime(_jamSelesai!),
          kuota: kuota,
          perlengkapan: _perlengkapanController.text.trim().isNotEmpty
              ? _perlengkapanController.text.trim()
              : null,
          biayaPeralatan: biayaPeralatan,
          biayaKonsumsi: biayaKonsumsi,
          biayaLainnya: biayaLainnya,
          sumberDana: _sumberDana.kode,
        );

        // 1. Update data event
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
            content: Text('Perubahan event dan susunan panitia berhasil disimpan!'),
            backgroundColor: AppColors.forest,
          ),
        );
      } else {
        final newEvent = EventModel(
          id: '',
          dibuatOleh: userId,
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          lokasiTeks: _lokasiController.text.trim(),
          lat: lat,
          lng: lng,
          tanggal: _tanggal!,
          jamMulai: _formatTime(_jamMulai!),
          jamSelesai: _formatTime(_jamSelesai!),
          kuota: kuota,
          perlengkapan: _perlengkapanController.text.trim().isNotEmpty
              ? _perlengkapanController.text.trim()
              : null,
          biayaPeralatan: biayaPeralatan,
          biayaKonsumsi: biayaKonsumsi,
          biayaLainnya: biayaLainnya,
          sumberDana: _sumberDana.kode,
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

              // Judul Event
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

              // Deskripsi
              TextFormField(
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Kegiatan *',
                  hintText: 'Jelaskan tujuan dan rencana kegiatan bersih-bersih...',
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

              // Tanggal
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today, color: AppColors.forest),
                title: const Text('Tanggal Pelaksanaan *'),
                subtitle: Text(
                  _tanggal != null
                      ? DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_tanggal!)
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

              // Jam Mulai & Selesai
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule, color: AppColors.muted),
                      title: const Text('Jam Mulai *', style: TextStyle(fontSize: 13)),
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
                      leading: const Icon(Icons.schedule, color: AppColors.muted),
                      title: const Text('Jam Selesai *', style: TextStyle(fontSize: 13)),
                      subtitle: Text(
                        _jamSelesai != null ? _formatTime(_jamSelesai!) : '--:--',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: _pilihJamSelesai,
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Lokasi Teks
              TextFormField(
                controller: _lokasiController,
                decoration: const InputDecoration(
                  labelText: 'Titik Kumpul / Alamat *',
                  hintText: 'Contoh: Depan Gerbang Utama Taman Kota',
                  prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.forest),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Lokasi kegiatan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Koordinat Lat/Lng (Opsional)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Latitude (Opsional)',
                        hintText: '-6.2088',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Longitude (Opsional)',
                        hintText: '106.8456',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Bagian 3: Susunan Panitia Event (Kontrak Database 06)
              _buildSectionHeader('Susunan Panitia Event *'),
              const SizedBox(height: 4),
              Text(
                'Wajib diisi oleh 3 orang berbeda dari Anggota atau Pengurus.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 12),

              if (_isLoadingCalonPanitia)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.forest),
                  ),
                )
              else if (_errorCalonPanitia != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Gagal memuat calon panitia: $_errorCalonPanitia',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.brick),
                  ),
                )
              else ...[
                // Dropdown Ketua
                DropdownButtonFormField<String>(
                  initialValue: _selectedKetuaId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Ketua Panitia *',
                    prefixIcon: Icon(Icons.person_pin, color: AppColors.forest),
                  ),
                  items: _daftarCalonPanitia.map((c) {
                    return DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(
                        '${c.namaLengkap} (${c.labelRole})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedKetuaId = val;
                    });
                  },
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Ketua panitia wajib dipilih';
                    }
                    if (val == _selectedSekretarisId || val == _selectedBendaharaId) {
                      return 'Ketua tidak boleh sama dengan posisi lain';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Dropdown Sekretaris
                DropdownButtonFormField<String>(
                  initialValue: _selectedSekretarisId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Sekretaris *',
                    prefixIcon: Icon(Icons.edit_note_outlined, color: AppColors.forest),
                  ),
                  items: _daftarCalonPanitia.map((c) {
                    return DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(
                        '${c.namaLengkap} (${c.labelRole})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedSekretarisId = val;
                    });
                  },
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Sekretaris wajib dipilih';
                    }
                    if (val == _selectedKetuaId || val == _selectedBendaharaId) {
                      return 'Sekretaris tidak boleh sama dengan posisi lain';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Dropdown Bendahara
                DropdownButtonFormField<String>(
                  initialValue: _selectedBendaharaId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Bendahara *',
                    prefixIcon: Icon(Icons.account_balance_outlined, color: AppColors.forest),
                  ),
                  items: _daftarCalonPanitia.map((c) {
                    return DropdownMenuItem<String>(
                      value: c.id,
                      child: Text(
                        '${c.namaLengkap} (${c.labelRole})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedBendaharaId = val;
                    });
                  },
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Bendahara wajib dipilih';
                    }
                    if (val == _selectedKetuaId || val == _selectedSekretarisId) {
                      return 'Bendahara tidak boleh sama dengan posisi lain';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 24),

              // Bagian 4: Peserta & Perlengkapan
              _buildSectionHeader('Peserta & Perlengkapan'),
              const SizedBox(height: 12),

              // Kuota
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

              // Perlengkapan
              TextFormField(
                controller: _perlengkapanController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Perlengkapan yang Perlu Dibawa (Opsional)',
                  hintText: 'Contoh: Sarung tangan karet, sepatu bot, tumbler pribadi...',
                  prefixIcon: Icon(Icons.backpack_outlined, color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 24),

              // Bagian 5: Rencana Biaya & Sumber Dana (FR-23)
              _buildSectionHeader('Rencana Biaya & Sumber Dana'),
              const SizedBox(height: 4),
              Text(
                'Estimasi anggaran dalam rupiah. Total dihitung otomatis.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _biayaPeralatanController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Biaya Peralatan (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final n = int.tryParse(val.trim());
                    if (n == null || n < 0) {
                      return 'Biaya tidak boleh negatif';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _biayaKonsumsiController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Biaya Konsumsi (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final n = int.tryParse(val.trim());
                    if (n == null || n < 0) {
                      return 'Biaya tidak boleh negatif';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _biayaLainnyaController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Biaya Lainnya (Rp)',
                  prefixText: 'Rp ',
                ),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final n = int.tryParse(val.trim());
                    if (n == null || n < 0) {
                      return 'Biaya tidak boleh negatif';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Card Total Rencana Biaya Otomatis
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.forest.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Rencana Biaya',
                      style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _currencyFormat.format(_totalBiaya),
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: AppColors.forest,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sumber Dana Dropdown
              DropdownButtonFormField<SumberDanaEvent>(
                initialValue: _sumberDana,
                decoration: const InputDecoration(
                  labelText: 'Sumber Dana *',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: AppColors.muted),
                ),
                items: SumberDanaEvent.values.map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(s.label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _sumberDana = val;
                    });
                  }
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
                  label: widget.isEditMode ? 'Simpan Perubahan' : 'Terbitkan Event',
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
