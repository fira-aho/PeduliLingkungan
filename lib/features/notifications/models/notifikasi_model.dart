import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Jenis notifikasi dalam aplikasi Peduli Lingkungan (PRD v1.0).
enum JenisNotifikasi {
  usulanDisetujui('usulan_disetujui', 'Usulan Disetujui', Icons.check_circle_outline, AppColors.forest),
  usulanDitolak('usulan_ditolak', 'Usulan Ditolak', Icons.cancel_outlined, AppColors.brick),
  usulanBaru('usulan_masuk', 'Usulan Masuk', Icons.add_task_outlined, AppColors.forest),
  panitiaDitunjuk('ditunjuk_panitia', 'Tugas Panitia', Icons.badge_outlined, AppColors.forest),
  panitiaDiganti('panitia_diganti', 'Panitia Diganti', Icons.swap_horiz_outlined, AppColors.terracotta),
  fotoMenunggu('foto_menunggu', 'Foto Menunggu', Icons.photo_library_outlined, AppColors.terracotta),
  fotoDisetujui('foto_disetujui', 'Foto Disetujui', Icons.check_circle_outline, AppColors.forest),
  fotoDitolak('foto_ditolak', 'Foto Ditolak', Icons.highlight_off_outlined, AppColors.brick),
  pengumuman('pengumuman', 'Pengumuman', Icons.campaign_outlined, AppColors.forest),
  pengingatH2('pengingat_h2', 'Pengingat Event', Icons.notifications_active_outlined, AppColors.terracotta),
  pengingatH1('pengingat_h1', 'Pengingat Event', Icons.notifications_active_outlined, AppColors.terracotta),
  eventDibatalkan('event_dibatalkan', 'Event Dibatalkan', Icons.event_busy_outlined, AppColors.brick),
  eventDiundur('event_diundur', 'Event Diundur', Icons.update_outlined, AppColors.terracotta),
  lainnya('lainnya', 'Pemberitahuan', Icons.notifications_outlined, AppColors.ink);

  final String kode;
  final String label;
  final IconData ikon;
  final Color warna;

  const JenisNotifikasi(this.kode, this.label, this.ikon, this.warna);

  static JenisNotifikasi fromKode(String? kode) {
    if (kode == null || kode.isEmpty) return JenisNotifikasi.lainnya;
    for (final j in JenisNotifikasi.values) {
      if (j.kode == kode) return j;
    }
    return JenisNotifikasi.lainnya;
  }
}

/// Model data notifikasi dari tabel `public.notifikasi`.
class NotifikasiModel {
  final String id;
  final String userId;
  final JenisNotifikasi jenis;
  final String judul;
  final String isi;
  final String? usulanId;
  final String? eventId;
  final bool dibaca;
  final DateTime dibuatPada;

  const NotifikasiModel({
    required this.id,
    required this.userId,
    required this.jenis,
    required this.judul,
    required this.isi,
    this.usulanId,
    this.eventId,
    required this.dibaca,
    required this.dibuatPada,
  });

  factory NotifikasiModel.fromJson(Map<String, dynamic> json) {
    return NotifikasiModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      jenis: JenisNotifikasi.fromKode(json['jenis'] as String?),
      judul: json['judul'] as String? ?? 'Pemberitahuan',
      isi: json['isi'] as String? ?? '',
      usulanId: json['usulan_id'] as String?,
      eventId: json['event_id'] as String?,
      dibaca: json['dibaca'] as bool? ?? false,
      dibuatPada: json['dibuat_pada'] != null
          ? DateTime.parse(json['dibuat_pada'] as String).toLocal()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jenis': jenis.kode,
      'judul': judul,
      'isi': isi,
      'usulan_id': usulanId,
      'event_id': eventId,
      'dibaca': dibaca,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }

  NotifikasiModel copyWith({bool? dibaca}) {
    return NotifikasiModel(
      id: id,
      userId: userId,
      jenis: jenis,
      judul: judul,
      isi: isi,
      usulanId: usulanId,
      eventId: eventId,
      dibaca: dibaca ?? this.dibaca,
      dibuatPada: dibuatPada,
    );
  }

  /// Teks waktu relatif (contoh: "Baru saja", "10 mnt lalu", "2 jam lalu", "Kemarin", "20 Nov")
  String get waktuRelatif {
    final sekarang = DateTime.now();
    final selisih = sekarang.difference(dibuatPada);

    if (selisih.inMinutes < 1) {
      return 'Baru saja';
    } else if (selisih.inMinutes < 60) {
      return '${selisih.inMinutes} mnt lalu';
    } else if (selisih.inHours < 24) {
      return '${selisih.inHours} jam lalu';
    } else if (selisih.inDays == 1) {
      return 'Kemarin';
    } else if (selisih.inDays < 7) {
      return '${selisih.inDays} hari lalu';
    } else {
      final bulan = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ][dibuatPada.month - 1];
      return '${dibuatPada.day} $bulan';
    }
  }
}
