import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/event_model.dart';

/// Layanan pengingat lokal (FR-12) untuk menjadwalkan notifikasi H-1 pada perangkat
/// setelah Anggota melakukan RSVP ke sebuah event.
/// Pengingat ini disimpan lokal di perangkat, bukan di database Supabase (PRD Bab 7).
class PengingatService {
  static final PengingatService _instance = PengingatService._internal();
  factory PengingatService() => _instance;
  PengingatService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Inisialisasi plugin notifikasi dan data timezone
  Future<void> inisialisasi() async {
    // flutter_local_notifications tidak didukung di Web
    if (kIsWeb) return;
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings darwinSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const LinuxInitializationSettings linuxSettings =
          LinuxInitializationSettings(defaultActionName: 'Open notification');

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
      );

      // v23+ menggunakan named parameter `settings:`
      await _notificationsPlugin.initialize(settings: initSettings);
      _isInitialized = true;
    } catch (e) {
      debugPrint('Gagal inisialisasi PengingatService: $e');
    }
  }

  /// Menghitung ID notifikasi unik berbasis ID event
  int _idNotifikasi(String eventId) {
    return eventId.hashCode.abs() % 2147483647;
  }

  /// Menjadwalkan pengingat H-1 pukul 07:00 WIB (atau waktu sebelum event jika kurang dari 1 hari)
  Future<bool> jadwalkanPengingatHMin1(EventModel event) async {
    try {
      await inisialisasi();

      final id = _idNotifikasi(event.id);

      // Parsing waktu mulai event
      final parts = event.jamMulai.split(':');
      final jam = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 7 : 7;
      final menit = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

      final waktuMulaiEvent = DateTime(
        event.tanggal.year,
        event.tanggal.month,
        event.tanggal.day,
        jam,
        menit,
      );

      final sekarang = DateTime.now();
      if (waktuMulaiEvent.isBefore(sekarang)) {
        // Event sudah lewat, tidak perlu dijadwalkan
        return false;
      }

      // H-1 pukul 07:00 WIB (atau sesuai jam mulai)
      DateTime waktuJadwal = DateTime(
        event.tanggal.year,
        event.tanggal.month,
        event.tanggal.day,
        7,
        0,
      ).subtract(const Duration(days: 1));

      // Jika H-1 07:00 sudah lewat dari waktu sekarang, jadwalkan 2 jam sebelum event atau sekarang + 1 menit
      if (waktuJadwal.isBefore(sekarang)) {
        waktuJadwal = waktuMulaiEvent.subtract(const Duration(hours: 2));
        if (waktuJadwal.isBefore(sekarang)) {
          waktuJadwal = sekarang.add(const Duration(minutes: 1));
        }
      }

      final tzScheduled = tz.TZDateTime.from(waktuJadwal, tz.local);

      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_event_channel',
          'Pengingat Kegiatan Lingkungan',
          channelDescription:
              'Notifikasi pengingat kegiatan H-1 untuk anggota yang terdaftar',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      // flutter_local_notifications tidak didukung di Web
      if (!kIsWeb) {
        // v23+ menggunakan semua named parameters; uiLocalNotificationDateInterpretation dihapus
        await _notificationsPlugin.zonedSchedule(
          id: id,
          title: 'Pengingat: ${event.judul}',
          body:
              'Kegiatan "${event.judul}" di ${event.lokasiTeks} akan dimulai pada ${event.rentangJam}. Pastikan perlengkapanmu siap!',
          scheduledDate: tzScheduled,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      debugPrint('Pengingat dijadwalkan untuk event ${event.judul} pada $tzScheduled');
      return true;
    } catch (e) {
      debugPrint('Gagal menjadwalkan pengingat: $e');
      return false;
    }
  }

  /// Membatalkan pengingat terjadwal ketika Anggota membatalkan RSVP
  Future<void> batalkanPengingat(String eventId) async {
    // flutter_local_notifications tidak didukung di Web
    if (kIsWeb) return;
    try {
      await inisialisasi();
      final id = _idNotifikasi(eventId);
      // v23+ menggunakan named parameter `id:`
      await _notificationsPlugin.cancel(id: id);
      debugPrint('Pengingat untuk event $eventId berhasil dibatalkan');
    } catch (e) {
      debugPrint('Gagal membatalkan pengingat: $e');
    }
  }
}

