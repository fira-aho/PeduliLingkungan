import 'package:intl/intl.dart';
import '../../../core/widgets/status_tag.dart';

/// Pilihan sumber dana yang sah sesuai skema database.
enum SumberDanaEvent {
  kasKomunitas('kas_komunitas', 'Kas Komunitas'),
  sponsor('sponsor', 'Sponsor'),
  donasi('donasi', 'Donasi'),
  swadaya('swadaya', 'Swadaya Peserta');

  final String kode;
  final String label;

  const SumberDanaEvent(this.kode, this.label);

  static SumberDanaEvent fromString(String? val) {
    return SumberDanaEvent.values.firstWhere(
      (e) => e.kode == val,
      orElse: () => SumberDanaEvent.swadaya,
    );
  }
}

/// Model data event bersih-bersih dari tabel `public.event`.
class EventModel {
  final String id;
  final String dibuatOleh;
  final String? usulanId;
  final String judul;
  final String deskripsi;
  final String lokasiTeks;
  final double? lat;
  final double? lng;
  final DateTime tanggal;
  final String jamMulai; // Format: 'HH:mm' atau 'HH:mm:ss'
  final String jamSelesai; // Format: 'HH:mm' atau 'HH:mm:ss'
  final int? kuota; // null = tanpa batas kuota
  final String? perlengkapan;
  final int biayaPeralatan;
  final int biayaKonsumsi;
  final int biayaLainnya;
  final String sumberDana;
  final bool dibatalkan;
  final double? estimasiSampahKg;
  final DateTime dibuatPada;
  final DateTime diubahPada;

  // Realisasi biaya (Migrasi 06: simpan_realisasi_biaya)
  final int? realisasiPeralatan;
  final int? realisasiKonsumsi;
  final int? realisasiLainnya;
  final String? realisasiCatatan;
  final String? realisasiDiisiOleh;
  final DateTime? realisasiDiisiPada;

  // Metadata hasil relasi atau penghitungan di aplikasi
  final int jumlahPeserta;
  final bool isUserTerdaftar;
  final String? namaPembuat;

  const EventModel({
    required this.id,
    required this.dibuatOleh,
    this.usulanId,
    required this.judul,
    required this.deskripsi,
    required this.lokasiTeks,
    this.lat,
    this.lng,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    this.kuota,
    this.perlengkapan,
    this.biayaPeralatan = 0,
    this.biayaKonsumsi = 0,
    this.biayaLainnya = 0,
    required this.sumberDana,
    this.dibatalkan = false,
    this.estimasiSampahKg,
    required this.dibuatPada,
    required this.diubahPada,
    this.realisasiPeralatan,
    this.realisasiKonsumsi,
    this.realisasiLainnya,
    this.realisasiCatatan,
    this.realisasiDiisiOleh,
    this.realisasiDiisiPada,
    this.jumlahPeserta = 0,
    this.isUserTerdaftar = false,
    this.namaPembuat,
  });

  /// Total dari ketiga komponen rencana biaya (FR-23)
  int get totalBiaya => biayaPeralatan + biayaKonsumsi + biayaLainnya;

  /// Total dari ketiga komponen realisasi biaya jika sudah diisi
  int? get totalRealisasi =>
      (realisasiPeralatan != null || realisasiKonsumsi != null || realisasiLainnya != null)
          ? (realisasiPeralatan ?? 0) + (realisasiKonsumsi ?? 0) + (realisasiLainnya ?? 0)
          : null;

  /// Penanda apakah realisasi biaya sudah pernah disimpan
  bool get sudahAdaRealisasi => realisasiDiisiPada != null;

  /// Label sumber dana dalam format ramah pengguna
  String get labelSumberDana => SumberDanaEvent.fromString(sumberDana).label;

  /// Format teks jumlah peserta dan kuota
  String get teksPeserta => kuota != null
      ? '$jumlahPeserta dari $kuota peserta'
      : '$jumlahPeserta peserta terdaftar';

  /// Apakah kuota pendaftaran sudah penuh
  bool get isPenuh => kuota != null && jumlahPeserta >= kuota!;

  /// Sisa kuota peserta yang masih dapat mendaftar
  int? get sisaKuota => kuota != null
    ? (kuota! - jumlahPeserta).clamp(0, kuota!).toInt()
    : null;
    
  /// Jam mulai dalam format ringkas 'HH:mm'
  String get formatJamMulai {
    final parts = jamMulai.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return jamMulai;
  }

  /// Jam selesai dalam format ringkas 'HH:mm'
  String get formatJamSelesai {
    final parts = jamSelesai.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return jamSelesai;
  }

  /// Rentang jam: '08:00 - 11:00 WIB'
  String get rentangJam => '$formatJamMulai - $formatJamSelesai WIB';

  /// Format tanggal lengkap bahasa Indonesia: 'Minggu, 15 November 2026'
  String get formatTanggalLengkap => formatTanggalIndonesia(tanggal);

  static const List<String> _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _namaBulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Format tanggal bahasa Indonesia menggunakan package:intl dengan fallback aman
  static String formatTanggalIndonesia(DateTime date, {bool sertakanNamaHari = true}) {
    try {
      if (sertakanNamaHari) {
        return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
      }
      return DateFormat('d MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      final hari = _namaHari[date.weekday - 1];
      final bulan = _namaBulan[date.month - 1];
      if (sertakanNamaHari) {
        return '$hari, ${date.day} $bulan ${date.year}';
      }
      return '${date.day} $bulan ${date.year}';
    }
  }

  /// Format tanggal singkat: '15 Nov 2026'
  static String formatTanggalSingkat(DateTime date) {
    try {
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (_) {
      final bulan = _namaBulanSingkat[date.month - 1];
      return '${date.day} $bulan ${date.year}';
    }
  }

  /// Status event dihitung secara dinamis dari waktu sekarang vs tanggal & jam event (PRD Bab 7)
  JenisStatus get status {
    if (dibatalkan) {
      return JenisStatus.dibatalkan;
    }

    final now = DateTime.now();

    final mulaiParts = jamMulai.split(':');
    final selesaiParts = jamSelesai.split(':');

    final jamM = mulaiParts.isNotEmpty ? int.tryParse(mulaiParts[0]) ?? 0 : 0;
    final menitM =
        mulaiParts.length > 1 ? int.tryParse(mulaiParts[1]) ?? 0 : 0;

    final jamS =
        selesaiParts.isNotEmpty ? int.tryParse(selesaiParts[0]) ?? 23 : 23;
    final menitS =
        selesaiParts.length > 1 ? int.tryParse(selesaiParts[1]) ?? 59 : 59;

    final waktuMulai = DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      jamM,
      menitM,
    );

    final waktuSelesai = DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      jamS,
      menitS,
    );

    if (now.isBefore(waktuMulai)) {
      return JenisStatus.akanDatang;
    } else if (now.isAfter(waktuSelesai)) {
      return JenisStatus.selesai;
    } else {
      return JenisStatus.berlangsung;
    }
  }

  /// Apakah event ini sudah selesai atau sedang berlangsung (bisa upload dokumentasi)
  bool get bisaUploadDokumentasi {
    final st = status;
    return st == JenisStatus.berlangsung || st == JenisStatus.selesai;
  }

  /// Apakah event masih bisa didaftar (RSVP) oleh anggota
  bool get bisaDaftar {
    return !dibatalkan && status == JenisStatus.akanDatang && !isPenuh;
  }

  factory EventModel.fromJson(
    Map<String, dynamic> json, {
    String? currentUserId,
  }) {
    // Parsing partisipasi jika disertakan lewat relasi Supabase
    int pesertaCount = 0;
    bool terdaftar = false;

    if (json['partisipasi'] is List) {
      final list = json['partisipasi'] as List;
      pesertaCount = list.length;
      if (currentUserId != null) {
        terdaftar = list.any((p) {
          if (p is Map) {
            return p['user_id'] == currentUserId;
          }
          return false;
        });
      }
    } else if (json['jumlah_peserta'] != null) {
      pesertaCount = (json['jumlah_peserta'] as num).toInt();
    }

    // Nama pembuat jika ada join profiles
    String? pembuat;
    if (json['profiles'] is Map) {
      pembuat = json['profiles']['nama_lengkap'] as String?;
    }

    return EventModel(
      id: json['id'] as String,
      dibuatOleh: json['dibuat_oleh'] as String,
      usulanId: json['usulan_id'] as String?,
      judul: (json['judul'] as String?) ?? '',
      deskripsi: (json['deskripsi'] as String?) ?? '',
      lokasiTeks: (json['lokasi_teks'] as String?) ?? '',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      tanggal: json['tanggal'] != null
          ? DateTime.parse(json['tanggal'] as String)
          : DateTime.now(),
      jamMulai: (json['jam_mulai'] as String?) ?? '08:00',
      jamSelesai: (json['jam_selesai'] as String?) ?? '11:00',
      kuota: json['kuota'] as int?,
      perlengkapan: json['perlengkapan'] as String?,
      biayaPeralatan: (json['biaya_peralatan'] as num?)?.toInt() ?? 0,
      biayaKonsumsi: (json['biaya_konsumsi'] as num?)?.toInt() ?? 0,
      biayaLainnya: (json['biaya_lainnya'] as num?)?.toInt() ?? 0,
      sumberDana: (json['sumber_dana'] as String?) ?? 'swadaya',
      dibatalkan: (json['dibatalkan'] as bool?) ?? false,
      estimasiSampahKg: (json['estimasi_sampah_kg'] as num?)?.toDouble(),
      dibuatPada: json['dibuat_pada'] != null
          ? DateTime.parse(json['dibuat_pada'] as String)
          : DateTime.now(),
      diubahPada: json['diubah_pada'] != null
          ? DateTime.parse(json['diubah_pada'] as String)
          : DateTime.now(),
      realisasiPeralatan: (json['realisasi_peralatan'] as num?)?.toInt(),
      realisasiKonsumsi: (json['realisasi_konsumsi'] as num?)?.toInt(),
      realisasiLainnya: (json['realisasi_lainnya'] as num?)?.toInt(),
      realisasiCatatan: json['realisasi_catatan'] as String?,
      realisasiDiisiOleh: json['realisasi_diisi_oleh'] as String?,
      realisasiDiisiPada: json['realisasi_diisi_pada'] != null
          ? DateTime.tryParse(json['realisasi_diisi_pada'] as String)
          : null,
      jumlahPeserta: pesertaCount,
      isUserTerdaftar: terdaftar,
      namaPembuat: pembuat,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'dibuat_oleh': dibuatOleh,
      if (usulanId != null) 'usulan_id': usulanId,
      'judul': judul,
      'deskripsi': deskripsi,
      'lokasi_teks': lokasiTeks,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      'tanggal':
          "${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}",
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      if (kuota != null) 'kuota': kuota,
      if (perlengkapan != null) 'perlengkapan': perlengkapan,
      'biaya_peralatan': biayaPeralatan,
      'biaya_konsumsi': biayaKonsumsi,
      'biaya_lainnya': biayaLainnya,
      'sumber_dana': sumberDana,
      'dibatalkan': dibatalkan,
      if (estimasiSampahKg != null) 'estimasi_sampah_kg': estimasiSampahKg,
    };
  }

  /// Payload untuk update event; menyertakan kolom nullable (`kuota`, `perlengkapan`, `lat`, `lng`)
  /// meskipun nilainya `null` agar penghapusan nilai di mode Edit tersimpan ke Supabase.
  Map<String, dynamic> toUpdateJson() {
    return {
      'judul': judul,
      'deskripsi': deskripsi,
      'lokasi_teks': lokasiTeks,
      'lat': lat,
      'lng': lng,
      'tanggal':
          "${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}",
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'kuota': kuota,
      'perlengkapan': perlengkapan,
      'biaya_peralatan': biayaPeralatan,
      'biaya_konsumsi': biayaKonsumsi,
      'biaya_lainnya': biayaLainnya,
      'sumber_dana': sumberDana,
      'dibatalkan': dibatalkan,
      if (estimasiSampahKg != null) 'estimasi_sampah_kg': estimasiSampahKg,
    };
  }

  EventModel copyWith({
    String? id,
    String? dibuatOleh,
    String? usulanId,
    String? judul,
    String? deskripsi,
    String? lokasiTeks,
    double? lat,
    double? lng,
    bool clearLatLng = false,
    DateTime? tanggal,
    String? jamMulai,
    String? jamSelesai,
    int? kuota,
    bool clearKuota = false,
    String? perlengkapan,
    bool clearPerlengkapan = false,
    int? biayaPeralatan,
    int? biayaKonsumsi,
    int? biayaLainnya,
    String? sumberDana,
    bool? dibatalkan,
    double? estimasiSampahKg,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    int? realisasiPeralatan,
    int? realisasiKonsumsi,
    int? realisasiLainnya,
    String? realisasiCatatan,
    String? realisasiDiisiOleh,
    DateTime? realisasiDiisiPada,
    int? jumlahPeserta,
    bool? isUserTerdaftar,
    String? namaPembuat,
  }) {
    return EventModel(
      id: id ?? this.id,
      dibuatOleh: dibuatOleh ?? this.dibuatOleh,
      usulanId: usulanId ?? this.usulanId,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      lokasiTeks: lokasiTeks ?? this.lokasiTeks,
      lat: clearLatLng ? null : (lat ?? this.lat),
      lng: clearLatLng ? null : (lng ?? this.lng),
      tanggal: tanggal ?? this.tanggal,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      kuota: clearKuota ? null : (kuota ?? this.kuota),
      perlengkapan:
          clearPerlengkapan ? null : (perlengkapan ?? this.perlengkapan),
      biayaPeralatan: biayaPeralatan ?? this.biayaPeralatan,
      biayaKonsumsi: biayaKonsumsi ?? this.biayaKonsumsi,
      biayaLainnya: biayaLainnya ?? this.biayaLainnya,
      sumberDana: sumberDana ?? this.sumberDana,
      dibatalkan: dibatalkan ?? this.dibatalkan,
      estimasiSampahKg: estimasiSampahKg ?? this.estimasiSampahKg,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      realisasiPeralatan: realisasiPeralatan ?? this.realisasiPeralatan,
      realisasiKonsumsi: realisasiKonsumsi ?? this.realisasiKonsumsi,
      realisasiLainnya: realisasiLainnya ?? this.realisasiLainnya,
      realisasiCatatan: realisasiCatatan ?? this.realisasiCatatan,
      realisasiDiisiOleh: realisasiDiisiOleh ?? this.realisasiDiisiOleh,
      realisasiDiisiPada: realisasiDiisiPada ?? this.realisasiDiisiPada,
      jumlahPeserta: jumlahPeserta ?? this.jumlahPeserta,
      isUserTerdaftar: isUserTerdaftar ?? this.isUserTerdaftar,
      namaPembuat: namaPembuat ?? this.namaPembuat,
    );
  }
}

/// Model data panitia event dari tabel `public.panitia_event`.
class PanitiaEventModel {
  final String jabatan; // 'ketua', 'sekretaris', 'bendahara'
  final String userId;
  final String namaLengkap;
  final String role;

  const PanitiaEventModel({
    required this.jabatan,
    required this.userId,
    required this.namaLengkap,
    required this.role,
  });

  /// Label jabatan yang rapi untuk ditampilkan di UI
  String get labelJabatan {
    switch (jabatan.toLowerCase()) {
      case 'ketua':
        return 'Ketua';
      case 'sekretaris':
        return 'Sekretaris';
      case 'bendahara':
        return 'Bendahara';
      default:
        return jabatan;
    }
  }

  factory PanitiaEventModel.fromJson(Map<String, dynamic> json) {
    String nama = 'Tanpa Nama';
    String peran = 'anggota';

    if (json['profiles'] != null && json['profiles'] is Map) {
      final p = json['profiles'] as Map<String, dynamic>;
      nama = p['nama_lengkap'] as String? ?? 'Tanpa Nama';
      peran = p['role'] as String? ?? 'anggota';
    }

    return PanitiaEventModel(
      jabatan: json['jabatan'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      namaLengkap: nama,
      role: peran,
    );
  }
}

/// Model untuk calon panitia dari tabel `public.profiles`.
class CalonPanitiaModel {
  final String id;
  final String namaLengkap;
  final String role;

  const CalonPanitiaModel({
    required this.id,
    required this.namaLengkap,
    required this.role,
  });

  /// Label peran kapital
  String get labelRole {
    if (role.toLowerCase() == 'pengurus') return 'Pengurus';
    if (role.toLowerCase() == 'anggota') return 'Anggota';
    return role;
  }

  factory CalonPanitiaModel.fromJson(Map<String, dynamic> json) {
    return CalonPanitiaModel(
      id: json['id'] as String? ?? '',
      namaLengkap: json['nama_lengkap'] as String? ?? 'Tanpa Nama',
      role: json['role'] as String? ?? 'anggota',
    );
  }
}

/// Model data pengumuman event dari tabel `public.pengumuman_event`.
class PengumumanEventModel {
  final String id;
  final String eventId;
  final String? penulisId;
  final String judul;
  final String isi;
  final DateTime dibuatPada;
  final String? namaPenulis;

  const PengumumanEventModel({
    required this.id,
    required this.eventId,
    this.penulisId,
    required this.judul,
    required this.isi,
    required this.dibuatPada,
    this.namaPenulis,
  });

  factory PengumumanEventModel.fromJson(Map<String, dynamic> json) {
    String? penulis;
    if (json['profiles'] is Map) {
      penulis = (json['profiles'] as Map)['nama_lengkap'] as String?;
    }

    return PengumumanEventModel(
      id: json['id'] as String? ?? '',
      eventId: json['event_id'] as String? ?? '',
      penulisId: json['penulis_id'] as String?,
      judul: (json['judul'] as String?) ?? '',
      isi: (json['isi'] as String?) ?? '',
      dibuatPada: json['dibuat_pada'] != null
          ? DateTime.parse(json['dibuat_pada'] as String)
          : DateTime.now(),
      namaPenulis: penulis,
    );
  }
}
