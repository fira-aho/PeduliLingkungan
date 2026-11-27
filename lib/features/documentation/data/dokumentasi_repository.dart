import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/dokumentasi_model.dart';

/// Repository untuk mengelola foto dokumentasi aksi lingkungan dan estimasi sampah (Paket 5 - Kevin).
class DokumentasiRepository {
  /// Ukuran maksimal berkas foto (5 MB), sesuai kebijakan bucket `dokumentasi`.
  static const int maxUkuranFotoBytes = 5 * 1024 * 1024;

  /// Ekstensi berkas foto yang diizinkan oleh bucket `dokumentasi`.
  static const Set<String> ekstensiDiizinkan = {'jpg', 'jpeg', 'png', 'webp'};

  final SupabaseClient _client;

  DokumentasiRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Menentukan ekstensi huruf kecil dari [namaFile] dengan cadangan [mimeType].
  static String tentukanEkstensi({required String namaFile, String? mimeType}) {
    final nama = namaFile.trim();
    if (nama.contains('.')) {
      final ext = nama.split('.').last.toLowerCase();
      if (ext.isNotEmpty) return ext;
    }
    switch (mimeType?.toLowerCase()) {
      case 'image/jpeg':
      case 'image/jpg':
        return 'jpg';
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      default:
        return '';
    }
  }

  /// Memvalidasi ekstensi (`jpg`, `jpeg`, `png`, `webp`) dan ukuran berkas (maks 5 MB).
  static void validasiFoto({
    required Uint8List bytes,
    required String ekstensi,
  }) {
    final ext = ekstensi.trim().toLowerCase();
    if (!ekstensiDiizinkan.contains(ext)) {
      throw Exception(
        'Format foto tidak didukung. Gunakan file JPG, JPEG, PNG, atau WEBP.',
      );
    }
    if (bytes.isEmpty) {
      throw Exception('Berkas foto kosong atau tidak valid.');
    }
    if (bytes.lengthInBytes > maxUkuranFotoBytes) {
      final ukuranMb = (bytes.lengthInBytes / (1024 * 1024)).toStringAsFixed(1);
      throw Exception(
        'Ukuran foto terlalu besar ($ukuranMb MB). Maksimal 5 MB.',
      );
    }
  }

  /// Memetakan ekstensi foto ke Content-Type MIME sesuai bucket `dokumentasi`.
  static String contentTypeDariEkstensi(String ekstensi) {
    switch (ekstensi.trim().toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        throw Exception(
          'Format foto tidak didukung. Gunakan file JPG, JPEG, PNG, atau WEBP.',
        );
    }
  }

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
    validasiFoto(bytes: bytes, ekstensi: ekstensi);
    final ext = ekstensi.trim().toLowerCase();
    final contentType = contentTypeDariEkstensi(ext);

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belum masuk.');
    }

    final path = '$eventId/$userId/${jenis.kode}_${DateTime.now().millisecondsSinceEpoch}.$ext';

    // 1. Upload file ke storage bucket 'dokumentasi'
    await _client.storage.from('dokumentasi').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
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
