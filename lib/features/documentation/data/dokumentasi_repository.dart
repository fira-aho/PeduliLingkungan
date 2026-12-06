import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/dokumentasi_model.dart';

/// Repository untuk mengelola dokumentasi aksi lingkungan (foto before-after, laporan PDF)
/// dan estimasi sampah (Paket 5 - Kevin & Revisi Laporan Tertulis).
class DokumentasiRepository {
  /// Ukuran maksimal berkas dokumentasi (5 MB), sesuai kebijakan bucket `dokumentasi`.
  static const int maxUkuranFotoBytes = 5 * 1024 * 1024;
  static const int maxUkuranBerkasBytes = maxUkuranFotoBytes;

  /// Ekstensi berkas foto yang diizinkan oleh bucket `dokumentasi`.
  static const Set<String> ekstensiDiizinkan = {'jpg', 'jpeg', 'png', 'webp'};

  /// Ekstensi berkas dokumen laporan tertulis yang diizinkan.
  static const Set<String> ekstensiPdfDiizinkan = {'pdf'};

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
      case 'application/pdf':
        return 'pdf';
      default:
        return '';
    }
  }

  static void _validasiBerkas({
    required Uint8List bytes,
    required String ekstensi,
    required Set<String> ekstensiSah,
    required String pesanFormat,
    required String labelJenis,
  }) {
    final ext = ekstensi.trim().toLowerCase();
    if (!ekstensiSah.contains(ext)) {
      throw Exception(pesanFormat);
    }
    if (bytes.isEmpty) {
      throw Exception('Berkas $labelJenis kosong atau tidak valid.');
    }
    if (bytes.lengthInBytes > maxUkuranBerkasBytes) {
      final ukuranMb = (bytes.lengthInBytes / (1024 * 1024)).toStringAsFixed(1);
      throw Exception(
        'Ukuran $labelJenis terlalu besar ($ukuranMb MB). Maksimal 5 MB.',
      );
    }
  }

  /// Memvalidasi ekstensi (`jpg`, `jpeg`, `png`, `webp`) dan ukuran berkas foto (maks 5 MB).
  static void validasiFoto({
    required Uint8List bytes,
    required String ekstensi,
  }) {
    _validasiBerkas(
      bytes: bytes,
      ekstensi: ekstensi,
      ekstensiSah: ekstensiDiizinkan,
      pesanFormat: 'Format foto tidak didukung. Gunakan file JPG, JPEG, PNG, atau WEBP.',
      labelJenis: 'foto',
    );
  }

  /// Memvalidasi ekstensi (`pdf`) dan ukuran berkas laporan tertulis (maks 5 MB).
  static void validasiPdf({
    required Uint8List bytes,
    required String ekstensi,
  }) {
    _validasiBerkas(
      bytes: bytes,
      ekstensi: ekstensi,
      ekstensiSah: ekstensiPdfDiizinkan,
      pesanFormat: 'Format berkas tidak didukung. Gunakan file PDF.',
      labelJenis: 'berkas PDF',
    );
  }

  /// Memvalidasi berkas sesuai [jenis] dokumentasi (foto untuk sebelum/sesudah, PDF untuk laporan).
  static void validasiUntukJenis({
    required JenisDokumentasi jenis,
    required Uint8List bytes,
    required String ekstensi,
  }) {
    if (jenis == JenisDokumentasi.laporan) {
      validasiPdf(bytes: bytes, ekstensi: ekstensi);
    } else {
      validasiFoto(bytes: bytes, ekstensi: ekstensi);
    }
  }

  /// Memetakan ekstensi berkas dokumentasi ke Content-Type MIME sesuai bucket `dokumentasi`.
  static String contentTypeDariEkstensi(String ekstensi) {
    switch (ekstensi.trim().toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'pdf':
        return 'application/pdf';
      default:
        throw Exception(
          'Format berkas tidak didukung. Gunakan JPG, JPEG, PNG, WEBP, atau PDF.',
        );
    }
  }

  Future<String?> _buatSignedUrl(String path) async {
    try {
      return await _client.storage.from('dokumentasi').createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  /// Mengambil dokumentasi (sebelum, sesudah, laporan) yang diunggah pengguna aktif untuk event tertentu.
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
      final signedUrl = await _buatSignedUrl(model.fotoUrl) ??
          _client.storage.from('dokumentasi').getPublicUrl(model.fotoUrl);
      hasil[model.jenis] = model.copyWith(signedUrl: signedUrl);
    }

    return hasil;
  }

  /// Mengambil seluruh dokumentasi berstatus `disetujui` pada [eventId] untuk ditampilkan di Detail Event.
  Future<List<DokumentasiModel>> ambilDokumentasiDisetujui(String eventId) async {
    final response = await _client
        .from('dokumentasi')
        .select('''
          *,
          profiles:diunggah_oleh(nama_lengkap)
        ''')
        .eq('event_id', eventId)
        .eq('status', 'disetujui')
        .order('dibuat_pada', ascending: false);

    final hasil = <DokumentasiModel>[];
    for (final raw in (response as List)) {
      final model = DokumentasiModel.fromJson(raw as Map<String, dynamic>);
      final signedUrl = await _buatSignedUrl(model.fotoUrl);
      hasil.add(model.copyWith(signedUrl: signedUrl));
    }
    return hasil;
  }

  /// Mengambil seluruh dokumentasi pada [eventId] (termasuk menunggu/ditolak) untuk peninjauan Ketua Event.
  Future<List<DokumentasiModel>> ambilSemuaDokumentasiEvent(String eventId) async {
    final response = await _client
        .from('dokumentasi')
        .select('''
          *,
          profiles:diunggah_oleh(nama_lengkap)
        ''')
        .eq('event_id', eventId)
        .order('dibuat_pada', ascending: false);

    final hasil = <DokumentasiModel>[];
    for (final raw in (response as List)) {
      final model = DokumentasiModel.fromJson(raw as Map<String, dynamic>);
      final signedUrl = await _buatSignedUrl(model.fotoUrl);
      hasil.add(model.copyWith(signedUrl: signedUrl));
    }
    return hasil;
  }

  /// Menyetujui atau menolak item dokumentasi melalui RPC `tinjau_foto` (Migrasi 06).
  Future<void> tinjauDokumentasi({
    required String dokumentasiId,
    required bool setuju,
    String? alasan,
  }) async {
    await _client.rpc(
      'tinjau_foto',
      params: {
        'p_dokumentasi_id': dokumentasiId,
        'p_setuju': setuju,
        'p_alasan': setuju ? null : alasan?.trim(),
      },
    );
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

  /// Mengunggah berkas dokumentasi (foto sebelum/sesudah atau laporan tertulis PDF)
  /// dan menyimpannya ke database. Status verifikasi ditentukan otomatis oleh server (Migrasi 06).
  Future<DokumentasiModel> unggahFoto({
    required String eventId,
    required JenisDokumentasi jenis,
    required Uint8List bytes,
    required String ekstensi,
  }) async {
    validasiUntukJenis(jenis: jenis, bytes: bytes, ekstensi: ekstensi);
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

    // 2. Cek apakah record sudah pernah ada (untuk update/unggah ulang item ditolak)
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

    final signedUrl = await _buatSignedUrl(path) ??
        _client.storage.from('dokumentasi').getPublicUrl(path);

    return DokumentasiModel.fromJson(row, signedUrl: signedUrl);
  }
}
