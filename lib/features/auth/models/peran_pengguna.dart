/// Peran pengguna dalam aplikasi Peduli Lingkungan.
enum PeranPengguna {
  anggota,
  pengurus;

  /// Mengonversi nilai teks role dari database ke [PeranPengguna].
  static PeranPengguna fromString(String? role) {
    if (role != null && role.trim().toLowerCase() == 'pengurus') {
      return PeranPengguna.pengurus;
    }
    return PeranPengguna.anggota;
  }
}
