import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/dokumentasi_model.dart';

/// Repository untuk mengelola foto dokumentasi aksi lingkungan dan estimasi sampah (Paket 5 - Kevin).
class DokumentasiRepository {
  final SupabaseClient _client;

  DokumentasiRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Mengambil foto dokumentasi (sebelum dan sesudah) yang diunggah oleh pengguna yang sedang login untuk event tertentu.
  Future<Map<JenisDokumentasi, DokumentasiModel>> ambilDokumentasiSaya(String eventId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belum masuk.');
    }

    final response = await _client
        .from('dokumentasi')
        .select()
        .eq('event_id', eventId)
        .eq('diunggah_oleh', userId);

    final Map<JenisDokumentasi, DokumentasiModel> hasil = {};

    for (final item in (response as List)) {
      final model = DokumentasiModel.fromJson(item as Map<String, dynamic>);
      String? signedUrl;
      try {
        signedUrl = await _client.storage
            .from('dokumentasi')
            .createSignedUrl(model.fotoUrl, 3600);
      } catch (_) {
        signedUrl = _client.storage.from('dokumentasi').getPublicUrl(model.fotoUrl);
      }
      hasil[model.jenis] = model.copyWith(signedUrl: signedUrl);
    }

    return hasil;
  }

  /// Mengambil data estimasi sampah dari tabel `public.event`.
  Future<double?> ambilEstimasiSampah(String eventId) async {
    final response = await _client
        .from('event')
        .select('estimasi_sampah_kg')
        .eq('id', eventId)
        .single();

    final val = response['estimasi_sampah_kg'];
    if (val == null) return null;
    return (val as num).toDouble();
  }

  /// Memperbarui nilai estimasi sampah kegiatan (khusus Pengurus / Panitia, FR-14).
  Future<void> simpanEstimasiSampah(String eventId, double estimasiKg) async {
    await _client.from('event').update({
      'estimasi_sampah_kg': estimasiKg,
    }).eq('id', eventId);
  }

  /// Mengunggah berkas foto sebelum/sesudah dan menyimpannya ke database.
  /// Status verifikasi ditentukan otomatis oleh server (Migrasi 06).
  Future<DokumentasiModel> unggahFoto({
    required String eventId,
    required JenisDokumentasi jenis,
    required Uint8List bytes,
    required String ekstensi,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belum masuk.');
    }

    final path = '$eventId/${userId}_${jenis.kode}_${DateTime.now().millisecondsSinceEpoch}.$ekstensi';

    // 1. Upload file ke storage bucket 'dokumentasi'
    await _client.storage.from('dokumentasi').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: ekstensi.toLowerCase() == 'png' ? 'image/png' : 'image/jpeg',
            upsert: true,
          ),
        );

    // 2. Cek apakah record sudah pernah ada (untuk update/unggah ulang foto ditolak)
    final existing = await _client
        .from('dokumentasi')
        .select('id')
        .eq('event_id', eventId)
        .eq('diunggah_oleh', userId)
        .eq('jenis', jenis.kode)
        .maybeSingle();

    Map<String, dynamic> row;
    if (existing != null) {
      // Update record yang ada (status akan diatur ulang oleh trigger server)
      row = await _client
          .from('dokumentasi')
          .update({'foto_url': path})
          .eq('id', existing['id'] as String)
          .select()
          .single();
    } else {
      // Insert baru
      row = await _client.from('dokumentasi').insert({
        'event_id': eventId,
        'diunggah_oleh': userId,
        'jenis': jenis.kode,
        'foto_url': path,
      }).select().single();
    }

    String? signedUrl;
    try {
      signedUrl = await _client.storage.from('dokumentasi').createSignedUrl(path, 3600);
    } catch (_) {
      signedUrl = _client.storage.from('dokumentasi').getPublicUrl(path);
    }

    return DokumentasiModel.fromJson(row, signedUrl: signedUrl);
  }
}
