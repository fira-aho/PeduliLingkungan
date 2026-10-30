/// Peran pengguna dalam aplikasi Peduli Lingkungan.
enum PeranPengguna {
  anggota,
  pengurus,
  admin;

  /// Mengonversi nilai teks role dari database ke [PeranPengguna].
  static PeranPengguna fromString(String? role) {
    switch (role?.trim().toLowerCase()) {
      case 'pengurus':
        return PeranPengguna.pengurus;
      case 'admin':
        return PeranPengguna.admin;
      default:
        return PeranPengguna.anggota;
    }
  }
}
