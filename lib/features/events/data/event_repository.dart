import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/widgets/status_tag.dart';
import '../models/event_model.dart';
import '../models/partisipasi_model.dart';

/// Exception khusus untuk operasi Event
class EventException implements Exception {
  final String message;
  const EventException(this.message);

  @override
  String toString() => message;
}

/// Repository untuk mengelola data event, panitia, dan partisipasi di Supabase
class EventRepository {
  final SupabaseClient _client;

  EventRepository({SupabaseClient? client}) : _client = client ?? supabase;

  /// Mengambil daftar semua calon panitia dari tabel `public.profiles`
  /// yang memiliki role 'anggota' atau 'pengurus' urut `nama_lengkap`.
  Future<List<CalonPanitiaModel>> getCalonPanitia() async {
    try {
      final response = await _client
          .from('profiles')
          .select('id, nama_lengkap, role')
          .filter('role', 'in', ['anggota', 'pengurus'])
          .order('nama_lengkap', ascending: true);

      final rawList = response as List;
      return rawList
          .map((item) => CalonPanitiaModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat calon panitia: $e');
    }
  }

  /// Mengambil susunan panitia dari tabel `public.panitia_event` beserta nama_lengkap dari `profiles`.
  Future<List<PanitiaEventModel>> getPanitiaEvent(String eventId) async {
    try {
      final response = await _client
          .from('panitia_event')
          .select('''
            jabatan,
            user_id,
            profiles:user_id(nama_lengkap, role)
          ''')
          .eq('event_id', eventId);

      final rawList = response as List;
      return rawList
          .map((item) => PanitiaEventModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat susunan panitia: $e');
    }
  }

  /// Mengambil daftar semua event.
  /// Dapat difilter berdasarkan [searchQuery], [filterTanggal], [filterStatus], dan user aktif [currentUserId].
  Future<List<EventModel>> getEvents({
    String? searchQuery,
    DateTime? filterTanggal,
    JenisStatus? filterStatus,
    String? currentUserId,
  }) async {
    try {
      final query = _client.from('event').select('''
        *,
        profiles:dibuat_oleh(nama_lengkap),
        partisipasi(id, user_id)
      ''').order('tanggal', ascending: true).order('jam_mulai', ascending: true);

      final response = await query;
      final rawList = response as List;

      var events = rawList.map((item) {
        return EventModel.fromJson(
          item as Map<String, dynamic>,
          currentUserId: currentUserId,
        );
      }).toList();

      // Filter pencarian judul atau lokasi (case-insensitive)
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        events = events.where((e) {
          final matchJudul = e.judul.toLowerCase().contains(q);
          final matchLokasi = e.lokasiTeks.toLowerCase().contains(q);
          return matchJudul || matchLokasi;
        }).toList();
      }

      // Filter tanggal
      if (filterTanggal != null) {
        events = events.where((e) {
          return e.tanggal.year == filterTanggal.year &&
              e.tanggal.month == filterTanggal.month &&
              e.tanggal.day == filterTanggal.day;
        }).toList();
      }

      // Filter status yang dihitung dinamis
      if (filterStatus != null) {
        events = events.where((e) => e.status == filterStatus).toList();
      }

      return events;
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat daftar event: $e');
    }
  }

  /// Mengambil detail satu event berdasarkan [eventId].
  Future<EventModel> getEventDetail(
    String eventId, {
    String? currentUserId,
  }) async {
    try {
      final response = await _client
          .from('event')
          .select('''
            *,
            profiles:dibuat_oleh(nama_lengkap),
            partisipasi(id, user_id)
          ''')
          .eq('id', eventId)
          .single();

      return EventModel.fromJson(
        response,
        currentUserId: currentUserId,
      );
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat detail event: $e');
    }
  }

  /// Mengambil daftar peserta (RSVP) dari sebuah event
  Future<List<PartisipasiModel>> getPesertaEvent(String eventId) async {
    try {
      final response = await _client
          .from('partisipasi')
          .select('''
            id,
            event_id,
            user_id,
            dibuat_pada,
            profiles:user_id(nama_lengkap, role)
          ''')
          .eq('event_id', eventId)
          .order('dibuat_pada', ascending: true);

      final list = response as List;
      return list
          .map((item) => PartisipasiModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat daftar peserta: $e');
    }
  }

  /// Membuat event baru melalui RPC `buat_event` sesuai migrasi 06 & PRD/ERD.
  /// Wajib menyertakan [ketuaId], [sekretarisId], dan [bendaharaId].
  Future<EventModel> buatEvent({
    required EventModel event,
    required String ketuaId,
    required String sekretarisId,
    required String bendaharaId,
  }) async {
    try {
      final tanggalStr =
          "${event.tanggal.year.toString().padLeft(4, '0')}-${event.tanggal.month.toString().padLeft(2, '0')}-${event.tanggal.day.toString().padLeft(2, '0')}";

      final newEventId = await _client.rpc('buat_event', params: {
        'p_judul': event.judul,
        'p_deskripsi': event.deskripsi,
        'p_lokasi_teks': event.lokasiTeks,
        'p_lat': event.lat,
        'p_lng': event.lng,
        'p_tanggal': tanggalStr,
        'p_jam_mulai': event.jamMulai,
        'p_jam_selesai': event.jamSelesai,
        'p_kuota': event.kuota,
        'p_perlengkapan': event.perlengkapan,
        'p_biaya_peralatan': event.biayaPeralatan,
        'p_biaya_konsumsi': event.biayaKonsumsi,
        'p_biaya_lainnya': event.biayaLainnya,
        'p_sumber_dana': event.sumberDana,
        'p_ketua': ketuaId,
        'p_sekretaris': sekretarisId,
        'p_bendahara': bendaharaId,
      });

      return await getEventDetail(newEventId as String);
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal membuat event: $e');
    }
  }

  /// Menetapkan atau mengganti susunan panitia pada event yang sudah ada via RPC `tetapkan_panitia`.
  Future<void> tetapkanPanitia({
    required String eventId,
    required String ketuaId,
    required String sekretarisId,
    required String bendaharaId,
  }) async {
    try {
      await _client.rpc('tetapkan_panitia', params: {
        'p_event_id': eventId,
        'p_ketua': ketuaId,
        'p_sekretaris': sekretarisId,
        'p_bendahara': bendaharaId,
      });
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal menetapkan panitia: $e');
    }
  }

  /// Menyimpan atau memperbarui realisasi biaya event via RPC `simpan_realisasi_biaya` (Layar 29 / Tugas Bendahara).
  Future<void> simpanRealisasiBiaya({
    required String eventId,
    required int peralatan,
    required int konsumsi,
    required int lainnya,
    String? catatan,
  }) async {
    try {
      await _client.rpc('simpan_realisasi_biaya', params: {
        'p_event_id': eventId,
        'p_peralatan': peralatan,
        'p_konsumsi': konsumsi,
        'p_lainnya': lainnya,
        'p_catatan': (catatan == null || catatan.trim().isEmpty) ? null : catatan.trim(),
      });
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal menyimpan realisasi biaya: $e');
    }
  }

  /// Mengambil daftar pengumuman event dari tabel `pengumuman_event`
  /// (join `profiles:penulis_id(nama_lengkap)`) diurutkan `dibuat_pada` descending.
  Future<List<PengumumanEventModel>> getPengumumanEvent(String eventId) async {
    try {
      final response = await _client
          .from('pengumuman_event')
          .select('''
            id,
            event_id,
            penulis_id,
            judul,
            isi,
            dibuat_pada,
            profiles:penulis_id(nama_lengkap)
          ''')
          .eq('event_id', eventId)
          .order('dibuat_pada', ascending: false);

      final rawList = response as List;
      return rawList
          .map((item) =>
              PengumumanEventModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memuat pengumuman event: $e');
    }
  }

  /// Mengubah detail event (hanya untuk Pengurus/Admin)
  Future<EventModel> ubahEvent(EventModel event) async {
    try {
      final dataToUpdate = event.toUpdateJson();

      final response = await _client
          .from('event')
          .update(dataToUpdate)
          .eq('id', event.id)
          .select('''
            *,
            profiles:dibuat_oleh(nama_lengkap),
            partisipasi(id, user_id)
          ''')
          .single();

      return EventModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal memperbarui event: $e');
    }
  }

  /// Membatalkan event (hanya status dibatalkan yang disimpan, FR-15)
  Future<void> batalkanEvent(String eventId) async {
    try {
      await _client.from('event').update({
        'dibatalkan': true,
      }).eq('id', eventId);
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal membatalkan event: $e');
    }
  }

  /// Mendaftar (RSVP) ke event (FR-11)
  /// Memeriksa kuota dan status event terlebih dahulu.
  Future<void> rsvpEvent({
    required String eventId,
    required String userId,
  }) async {
    try {
      // 1. Ambil kondisi event saat ini
      final event = await getEventDetail(eventId, currentUserId: userId);

      if (event.dibatalkan) {
        throw const EventException('Event ini telah dibatalkan.');
      }
      if (event.status != JenisStatus.akanDatang) {
        throw const EventException(
            'Pendaftaran ditutup karena event sudah berlangsung atau selesai.');
      }
      if (event.isPenuh) {
        throw const EventException('Kuota peserta untuk event ini sudah penuh.');
      }
      if (event.isUserTerdaftar) {
        throw const EventException('Kamu sudah terdaftar di event ini.');
      }

      // 2. Simpan ke tabel partisipasi
      await _client.from('partisipasi').insert({
        'event_id': eventId,
        'user_id': userId,
      });
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal mendaftar event: $e');
    }
  }

  /// Membatalkan RSVP oleh pengguna
  Future<void> batalRsvpEvent({
    required String eventId,
    required String userId,
  }) async {
    try {
      await _client
          .from('partisipasi')
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw EventException(e.message);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal membatalkan pendaftaran: $e');
    }
  }
}
