/// Peran pengguna dalam aplikasi Peduli Lingkungan.
enum PeranPengguna {
  anggota,
  pengurus,
  admin;

  /// Mengonversi nilai teks role dari database ke [PeranPengguna].
  static PeranPengguna fromString(String? role) {
<<<<<<< HEAD
    switch (role?.trim().toLowerCase()) {
      case 'pengurus':
        return PeranPengguna.pengurus;
      case 'admin':
        return PeranPengguna.admin;
      default:
        return PeranPengguna.anggota;
    }
=======
    final r = role?.trim().toLowerCase();
    if (r == 'pengurus') {
      return PeranPengguna.pengurus;
    }
    if (r == 'admin') {
      return PeranPengguna.admin;
    }
    return PeranPengguna.anggota;
>>>>>>> main
  }
}
