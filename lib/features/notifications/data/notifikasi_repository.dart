import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/notifikasi_model.dart';

/// Repository untuk membaca dan memperbarui notifikasi pengguna (Paket 5 - Kevin).
class NotifikasiRepository {
  final SupabaseClient _client;

  NotifikasiRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Mengambil semua notifikasi milik pengguna yang sedang login, diurutkan dari yang terbaru.
  Future<List<NotifikasiModel>> ambilDaftarNotifikasi() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belum masuk. Silakan login terlebih dahulu.');
    }

    final response = await _client
        .from('notifikasi')
        .select()
        .eq('user_id', userId)
        .order('dibuat_pada', ascending: false);

    return (response as List)
        .map((e) => NotifikasiModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Menandai satu notifikasi sebagai sudah dibaca.
  Future<void> tandaiDibaca(String notifikasiId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client
        .from('notifikasi')
        .update({'dibaca': true})
        .eq('id', notifikasiId)
        .eq('user_id', userId);
  }

  /// Menandai seluruh notifikasi milik pengguna sebagai sudah dibaca.
  Future<void> tandaiSemuaDibaca() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client
        .from('notifikasi')
        .update({'dibaca': true})
        .eq('user_id', userId)
        .eq('dibaca', false);
  }

  /// Menghitung jumlah notifikasi yang belum dibaca (untuk lencana lonceng di Beranda).
  Future<int> hitungBelumDibaca() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0;

    final count = await _client
        .from('notifikasi')
        .count(CountOption.exact)
        .eq('user_id', userId)
        .eq('dibaca', false);

    return count;
  }
}
