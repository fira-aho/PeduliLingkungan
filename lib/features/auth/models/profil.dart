import 'peran_pengguna.dart';
export 'peran_pengguna.dart';

/// Model data profil pengguna dari tabel `public.profiles`.
class Profil {
  final String id;
  final String namaLengkap;
  final PeranPengguna peran;

  const Profil({
    required this.id,
    required this.namaLengkap,
    required this.peran,
  });

  /// Membuat instance [Profil] dari baris data tabel `public.profiles`.
  factory Profil.fromJson(Map<String, dynamic> json) {
    return Profil(
      id: json['id'] as String,
      namaLengkap: (json['nama_lengkap'] as String?) ?? '',
      peran: PeranPengguna.fromString(json['role'] as String?),
    );
  }

  /// Mengonversi [Profil] ke format Map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'role': peran.name,
    };
  }

  @override
  String toString() =>
      'Profil(id: $id, namaLengkap: $namaLengkap, peran: ${peran.name})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Profil &&
        other.id == id &&
        other.namaLengkap == namaLengkap &&
        other.peran == peran;
  }

  @override
  int get hashCode => Object.hash(id, namaLengkap, peran);
}
