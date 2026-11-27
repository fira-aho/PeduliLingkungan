import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tombol_utama.dart';

/// Layar 30: Buat Pengumuman (Tugas Sekretaris; cadangan Pengurus/Admin).
///
/// Mengirim pengumuman untuk peserta & panitia event melalui RPC `kirim_pengumuman`
/// sesuai kontrak migrasi `06_panitia_notifikasi_tugas.sql`.
class BuatPengumumanScreen extends StatefulWidget {
  final String eventId;

  const BuatPengumumanScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<BuatPengumumanScreen> createState() => _BuatPengumumanScreenState();
}

class _BuatPengumumanScreenState extends State<BuatPengumumanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _kirimPengumuman() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await supabase.rpc(
        'kirim_pengumuman',
        params: {
          'p_event_id': widget.eventId,
          'p_judul': _judulController.text.trim(),
          'p_isi': _isiController.text.trim(),
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengumuman berhasil dikirim kepada peserta & panitia.'),
          backgroundColor: AppColors.forest,
        ),
      );
      context.pop(true);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.brick,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pengumuman: $e'),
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
        title: const Text('Buat Pengumuman'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardTint,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(
                    color: AppColors.forest.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.campaign_outlined,
                      color: AppColors.forest,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pengumuman akan ditampilkan di halaman detail event dan dikirim sebagai notifikasi ke seluruh peserta serta panitia.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _judulController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengumuman *',
                  hintText: 'Contoh: Perubahan Titik Kumpul Sementara',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Judul pengumuman wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _isiController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Isi Pengumuman *',
                  hintText:
                      'Tuliskan informasi penting untuk peserta dan panitia kegiatan...',
                  alignLabelWithHint: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Isi pengumuman wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              if (_isSaving)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.forest),
                )
              else
                TombolUtama(
                  label: 'Kirim Pengumuman',
                  ikonAwal: Icons.send_outlined,
                  onPressed: _kirimPengumuman,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
