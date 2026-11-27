import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../models/status_usulan.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../models/usulan_event.dart';

/// Repository untuk mengelola operasi data usulan event dan dokumen proposal.
class UsulanRepository {
  final SupabaseClient _client;

  UsulanRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Mengambil daftar semua usulan masuk (khusus Pengurus).
  /// Dapat difilter berdasarkan [filterStatus].
  Future<List<UsulanEvent>> ambilDaftarUsulanMasuk({StatusUsulan? filterStatus}) async {
    dynamic query = _client.from('usulan_event').select(
          '*, pengaju:pengaju_id(id, nama_lengkap, role), peninjau:ditinjau_oleh(id, nama_lengkap, role)',
        );

    if (filterStatus != null) {
      query = query.eq('status', filterStatus.name);
    }

    final response = await query.order('dibuat_pada', ascending: false);
    return (response as List).map((e) => UsulanEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Mengambil daftar usulan milik pengguna yang sedang login (khusus Anggota).
  Future<List<UsulanEvent>> ambilUsulanSaya() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Pengguna belum masuk. Silakan masuk terlebih dahulu.');
    }

    final response = await _client
        .from('usulan_event')
        .select(
          '*, pengaju:pengaju_id(id, nama_lengkap, role), peninjau:ditinjau_oleh(id, nama_lengkap, role)',
        )
        .eq('pengaju_id', user.id)
        .order('dibuat_pada', ascending: false);

    return (response as List).map((e) => UsulanEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Mengambil satu usulan berdasarkan [id].
  Future<UsulanEvent> ambilDetailUsulan(String id) async {
    final response = await _client
        .from('usulan_event')
        .select(
          '*, pengaju:pengaju_id(id, nama_lengkap, role), peninjau:ditinjau_oleh(id, nama_lengkap, role)',
        )
        .eq('id', id)
        .single();

    return UsulanEvent.fromJson(response);
  }

  /// Mengunggah file proposal PDF ke bucket privat `proposal`.
  /// Batasan: format PDF, ukuran maksimal 5 MB.
  /// Mengembalikan path file di dalam bucket (misalnya: `<userId>/<timestamp>_<namaFile>.pdf`).
  Future<String> unggahProposal({
    required String userId,
    required Uint8List bytes,
    required String namaFile,
  }) async {
    // Validasi batas ukuran 5 MB
    const maxBytes = 5 * 1024 * 1024;
    if (bytes.lengthInBytes > maxBytes) {
      throw Exception('Ukuran file proposal melebihi batas maksimal 5 MB.');
    }

    // Bersihkan nama file dari karakter aneh
    final cleanName = namaFile.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '$userId/${timestamp}_$cleanName';

    await _client.storage.from('proposal').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            upsert: false,
          ),
        );

    return path;
  }

  /// Mendapatkan URL sementara (signed URL) untuk melihat/mengunduh file proposal PDF privat.
  Future<String> dapatkanUrlSignedProposal(String proposalPath) async {
    if (proposalPath.isEmpty) {
      throw Exception('Path proposal kosong.');
    }
    // URL berlaku selama 1 jam (3600 detik)
    final signedUrl = await _client.storage.from('proposal').createSignedUrl(
          proposalPath,
          3600,
        );
    return signedUrl;
  }

  /// Mengirim usulan event baru oleh Anggota (FR-04, FR-22, FR-23).
  Future<UsulanEvent> ajukanUsulan({
    required String judul,
    required String lokasiTeks,
    double? lat,
    double? lng,
    required DateTime tanggalDiusulkan,
    required String alasan,
    required String proposalPath,
    required String proposalNamaFile,
    required int biayaPeralatan,
    required int biayaKonsumsi,
    required int biayaLainnya,
    required SumberDana sumberDana,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Pengguna belum masuk.');
    }

    final dataInsert = {
      'pengaju_id': user.id,
      'judul': judul.trim(),
      'lokasi_teks': lokasiTeks.trim(),
      'lat': lat,
      'lng': lng,
      'tanggal_diusulkan': DateFormat('yyyy-MM-dd').format(tanggalDiusulkan),
      'alasan': alasan.trim(),
      'proposal_path': proposalPath,
      'proposal_nama_file': proposalNamaFile,
      'biaya_peralatan': biayaPeralatan,
      'biaya_konsumsi': biayaKonsumsi,
      'biaya_lainnya': biayaLainnya,
      'sumber_dana': sumberDana.kode,
      'status': StatusUsulan.menunggu.name,
    };

    final response = await _client.from('usulan_event').insert(dataInsert).select().single();
    return UsulanEvent.fromJson(response);
  }

  /// Menolak usulan event oleh Pengurus dengan alasan penolakan wajib (FR-06).
  /// Memanggil fungsi RPC database `tolak_usulan`.
  Future<void> tolakUsulan({
    required String usulanId,
    required String alasan,
  }) async {
    final alasanClean = alasan.trim();
    if (alasanClean.isEmpty) {
      throw Exception('Alasan penolakan wajib diisi.');
    }

    await _client.rpc(
      'tolak_usulan',
      params: {
        'p_usulan_id': usulanId,
        'p_alasan': alasanClean,
      },
    );
  }

  /// Menyetujui usulan event oleh Pengurus melalui Formulir Persetujuan (FR-24).
  /// Memanggil fungsi RPC database `setujui_usulan` (14 parameter sesuai migrasi 06).
  /// Mengembalikan ID Event yang terbit.
  Future<String?> setujuiUsulan({
    required String usulanId,
    required DateTime tanggal,
    required String jamMulai, // Format HH:mm atau HH:mm:ss
    required String jamSelesai, // Format HH:mm atau HH:mm:ss
    int? kuota,
    String? perlengkapan,
    required int biayaPeralatan,
    required int biayaKonsumsi,
    required int biayaLainnya,
    required SumberDana sumberDana,
    String? catatan,
    required String ketuaId,
    required String sekretarisId,
    required String bendaharaId,
  }) async {
    // Normalisasi format jam ke HH:mm:ss jika dibutuhkan
    String formatTime(String time) {
      final parts = time.trim().split(':');
      if (parts.length == 2) {
        return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:00';
      }
      return time;
    }

    final result = await _client.rpc(
      'setujui_usulan',
      params: {
        'p_usulan_id': usulanId,
        'p_tanggal': DateFormat('yyyy-MM-dd').format(tanggal),
        'p_jam_mulai': formatTime(jamMulai),
        'p_jam_selesai': formatTime(jamSelesai),
        'p_kuota': kuota,
        'p_perlengkapan': perlengkapan?.trim().isEmpty ?? true ? null : perlengkapan!.trim(),
        'p_biaya_peralatan': biayaPeralatan,
        'p_biaya_konsumsi': biayaKonsumsi,
        'p_biaya_lainnya': biayaLainnya,
        'p_sumber_dana': sumberDana.kode,
        'p_catatan': catatan?.trim().isEmpty ?? true ? null : catatan!.trim(),
        'p_ketua': ketuaId,
        'p_sekretaris': sekretarisId,
        'p_bendahara': bendaharaId,
      },
    );

    return result?.toString();
  }
}
