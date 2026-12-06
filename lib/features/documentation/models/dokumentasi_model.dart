/// Jenis berkas dokumentasi kegiatan (foto sebelum, foto sesudah, atau laporan tertulis PDF).
enum JenisDokumentasi {
  sebelum('sebelum', 'Foto Sebelum (Before)'),
  sesudah('sesudah', 'Foto Sesudah (After)'),
  laporan('laporan', 'Laporan Tertulis');

  final String kode;
  final String label;

  const JenisDokumentasi(this.kode, this.label);

  /// Apakah jenis dokumentasi ini berupa berkas PDF.
  bool get isPdf => this == JenisDokumentasi.laporan;

  static JenisDokumentasi fromKode(String? kode) {
    for (final j in JenisDokumentasi.values) {
      if (j.kode == kode) return j;
    }
    return JenisDokumentasi.sebelum;
  }
}

/// Status verifikasi dokumentasi (PRD v1.0, Migrasi 06).
enum StatusFotoDokumentasi {
  menunggu('menunggu', 'Menunggu Persetujuan'),
  disetujui('disetujui', 'Disetujui'),
  ditolak('ditolak', 'Ditolak');

  final String kode;
  final String label;

  const StatusFotoDokumentasi(this.kode, this.label);

  static StatusFotoDokumentasi fromKode(String? kode) {
    for (final s in StatusFotoDokumentasi.values) {
      if (s.kode == kode) return s;
    }
    return StatusFotoDokumentasi.menunggu;
  }
}

/// Model data dokumentasi dari tabel `public.dokumentasi`.
class DokumentasiModel {
  final String id;
  final String eventId;
  final String diunggahOleh;
  final JenisDokumentasi jenis;
  final String fotoUrl;
  final StatusFotoDokumentasi status;
  final String? alasanPenolakan;
  final String? ditinjauOleh;
  final DateTime? ditinjauPada;
  final DateTime dibuatPada;
  final String? namaPengunggah;

  // Signed URL temporary untuk menampilkan gambar atau membuka PDF dari storage privat
  final String? signedUrl;

  const DokumentasiModel({
    required this.id,
    required this.eventId,
    required this.diunggahOleh,
    required this.jenis,
    required this.fotoUrl,
    required this.status,
    this.alasanPenolakan,
    this.ditinjauOleh,
    this.ditinjauPada,
    required this.dibuatPada,
    this.namaPengunggah,
    this.signedUrl,
  });

  /// Nama berkas ringkas dari path storage.
  String get namaFile {
    final segments = fotoUrl.split('/');
    return segments.isNotEmpty && segments.last.isNotEmpty ? segments.last : fotoUrl;
  }

  factory DokumentasiModel.fromJson(Map<String, dynamic> json, {String? signedUrl}) {
    String? pengunggah;
    final profiles = json['profiles'];
    if (profiles is Map) {
      pengunggah = profiles['nama_lengkap'] as String?;
    }

    return DokumentasiModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      diunggahOleh: json['diunggah_oleh'] as String,
      jenis: JenisDokumentasi.fromKode(json['jenis'] as String?),
      fotoUrl: json['foto_url'] as String,
      status: StatusFotoDokumentasi.fromKode(json['status'] as String?),
      alasanPenolakan: json['alasan_penolakan'] as String?,
      ditinjauOleh: json['ditinjau_oleh'] as String?,
      ditinjauPada: json['ditinjau_pada'] != null
          ? DateTime.parse(json['ditinjau_pada'] as String).toLocal()
          : null,
      dibuatPada: json['dibuat_pada'] != null
          ? DateTime.parse(json['dibuat_pada'] as String).toLocal()
          : DateTime.now(),
      namaPengunggah: pengunggah,
      signedUrl: signedUrl,
    );
  }

  DokumentasiModel copyWith({
    String? signedUrl,
    StatusFotoDokumentasi? status,
    String? alasanPenolakan,
    String? namaPengunggah,
  }) {
    return DokumentasiModel(
      id: id,
      eventId: eventId,
      diunggahOleh: diunggahOleh,
      jenis: jenis,
      fotoUrl: fotoUrl,
      status: status ?? this.status,
      alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
      ditinjauOleh: ditinjauOleh,
      ditinjauPada: ditinjauPada,
      dibuatPada: dibuatPada,
      namaPengunggah: namaPengunggah ?? this.namaPengunggah,
      signedUrl: signedUrl ?? this.signedUrl,
    );
  }
}
