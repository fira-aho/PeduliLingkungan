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

/// Repository untuk mengelola data event dan partisipasi di Supabase
class EventRepository {
  final SupabaseClient _client;

  EventRepository({SupabaseClient? client}) : _client = client ?? supabase;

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
    } catch (e) {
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
    } catch (e) {
      throw EventException('Gagal memuat daftar peserta: $e');
    }
  }

  /// Membuat event baru (hanya untuk Pengurus/Admin)
  Future<EventModel> buatEvent(EventModel event) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const EventException('Sesi login tidak ditemukan. Silakan login ulang.');
      }

      final dataToInsert = event.toInsertJson();
      dataToInsert['dibuat_oleh'] = userId;

      final response = await _client
          .from('event')
          .insert(dataToInsert)
          .select('''
            *,
            profiles:dibuat_oleh(nama_lengkap),
            partisipasi(id, user_id)
          ''')
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      if (e is EventException) rethrow;
      throw EventException('Gagal membuat event: $e');
    }
  }

  /// Mengubah detail event (hanya untuk Pengurus/Admin)
  Future<EventModel> ubahEvent(EventModel event) async {
    try {
      final dataToUpdate = event.toInsertJson();
      // Jangan timpa dibuat_oleh atau dibuat_pada
      dataToUpdate.remove('dibuat_oleh');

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
    } catch (e) {
      throw EventException('Gagal memperbarui event: $e');
    }
  }

  /// Membatalkan event (hanya status dibatalkan yang disimpan, FR-15)
  Future<void> batalkanEvent(String eventId) async {
    try {
      await _client.from('event').update({
        'dibatalkan': true,
      }).eq('id', eventId);
    } catch (e) {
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
    } catch (e) {
      throw EventException('Gagal membatalkan pendaftaran: $e');
    }
  }
}