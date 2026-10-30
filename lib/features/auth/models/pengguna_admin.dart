import 'peran_pengguna.dart';

/// Model pengguna untuk daftar pengguna yang diakses oleh Admin.
class PenggunaAdmin {
  final String id;
  final String namaLengkap;
  final String email;
  final PeranPengguna peran;
  final DateTime dibuatPada;

  const PenggunaAdmin({
    required this.id,
    required this.namaLengkap,
    required this.email,
    required this.peran,
    required this.dibuatPada,
  });

  /// Membuat instance [PenggunaAdmin] dari hasil fungsi database `daftar_pengguna`.
  factory PenggunaAdmin.fromJson(Map<String, dynamic> json) {
    final rawDibuatPada = json['dibuat_pada'];
    final DateTime tanggalDibuat;
    if (rawDibuatPada is DateTime) {
      tanggalDibuat = rawDibuatPada;
    } else if (rawDibuatPada is String) {
      tanggalDibuat = DateTime.parse(rawDibuatPada);
    } else {
      tanggalDibuat = DateTime.now();
    }

    return PenggunaAdmin(
      id: json['id'] as String,
      namaLengkap: (json['nama_lengkap'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      peran: PeranPengguna.fromString(json['role'] as String?),
      dibuatPada: tanggalDibuat,
    );
  }

  /// Mengonversi [PenggunaAdmin] ke format Map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'email': email,
      'role': peran.name,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }

  @override
  String toString() =>
      'PenggunaAdmin(id: $id, namaLengkap: $namaLengkap, email: $email, peran: ${peran.name}, dibuatPada: $dibuatPada)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PenggunaAdmin &&
        other.id == id &&
        other.namaLengkap == namaLengkap &&
        other.email == email &&
        other.peran == peran &&
        other.dibuatPada == dibuatPada;
  }

  @override
  int get hashCode => Object.hash(id, namaLengkap, email, peran, dibuatPada);
}

