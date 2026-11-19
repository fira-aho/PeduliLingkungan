import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../router/aturan_akses.dart';
import '../supabase/supabase_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Lonceng notifikasi dengan lencana jumlah belum dibaca (FR-25), untuk semua peran.
/// Jumlah diambil dari tabel `notifikasi` milik pengguna yang login dengan `dibaca = false`,
/// lalu dimuat ulang setiap kali pengguna kembali dari Pusat Notifikasi (layar 15).
class LoncengNotifikasi extends StatefulWidget {
  /// Sumber jumlah belum dibaca. Bawaan: hitung langsung dari Supabase.
  /// Bisa diganti untuk pengujian atau pratinjau.
  final Future<int> Function()? hitungBelumDibaca;

  const LoncengNotifikasi({
    super.key,
    this.hitungBelumDibaca,
  });

  /// Menghitung notifikasi belum dibaca milik pengguna yang login.
  /// Aturan akses database hanya mengizinkan membaca notifikasi milik sendiri.
  static Future<int> hitungDariSupabase() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return 0;
    return supabase
        .from('notifikasi')
        .count(CountOption.exact)
        .eq('user_id', userId)
        .eq('dibaca', false);
  }

  @override
  State<LoncengNotifikasi> createState() => _LoncengNotifikasiState();
}

class _LoncengNotifikasiState extends State<LoncengNotifikasi> {
  int _belumDibaca = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final jumlah = await (widget.hitungBelumDibaca ?? LoncengNotifikasi.hitungDariSupabase)();
      if (mounted) setState(() => _belumDibaca = jumlah);
    } catch (_) {
      // Gagal memuat (misalnya tanpa koneksi): lonceng tetap bisa dibuka, hanya lencananya tidak tampil.
    }
  }

  Future<void> _buka() async {
    await context.push(Rute.notifikasi);
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    final label = _belumDibaca > 0
        ? 'Notifikasi, $_belumDibaca belum dibaca'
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
                onPressed: _buka,
                color: AppColors.forest,
                icon: const Icon(Icons.notifications_outlined),
              ),
            ),
            if (_belumDibaca > 0)
              Positioned(
                top: 6,
                right: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      _belumDibaca > 9 ? '9+' : '$_belumDibaca',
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
