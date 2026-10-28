import '../../features/auth/models/peran_pengguna.dart';

/// Alamat semua rute aplikasi. Pakai konstanta ini, jangan menulis alamat langsung.
abstract final class Rute {
  static const splash = '/splash';
  static const masuk = '/masuk';
  static const daftar = '/daftar';
  static const beranda = '/beranda';
  static const event = '/event';
  static const buatEvent = '/event/buat';
  static const usulanSaya = '/usulan';
  static const ajukanUsulan = '/usulan/ajukan';
  static const usulanMasuk = '/usulan-masuk';
  static const profil = '/profil';
  static const notifikasi = '/notifikasi';

  static String detailEvent(String id) => '/event/$id';
}

/// Rute yang hanya boleh dibuka Pengurus (FR-19).
/// Pemegang paket lain: kabari pemegang Paket 2 untuk menambah pola saat membuat layar Pengurus baru.
final List<RegExp> _polaKhususPengurus = [
  RegExp(r'^/usulan-masuk(/.*)?$'), // Daftar dan Detail Usulan Masuk, Formulir Persetujuan
  RegExp(r'^/event/buat$'), // Form Buat Event
  RegExp(r'^/event/[^/]+/ubah$'), // Form Edit Event
];

/// Rute yang hanya untuk Anggota (Usulan Saya, Form Ajukan Usulan, Pusat Notifikasi).
final List<RegExp> _polaKhususAnggota = [
  RegExp(r'^/usulan(/.*)?$'),
  RegExp(r'^/notifikasi$'),
];

const _ruteTamu = {Rute.masuk, Rute.daftar};

/// Menentukan ke mana pengguna diarahkan sebelum sebuah rute dibuka.
/// Mengembalikan alamat tujuan, atau `null` jika rute boleh dibuka.
///
/// [splashSelesai] bernilai `false` selama waktu tampil minimal Splash saat aplikasi baru dibuka.
/// [peran] bernilai `null` saat pengguna sudah login tetapi profilnya belum selesai dimuat.
String? tentukanRedirect({
  required String lokasi,
  required bool splashSelesai,
  required bool sudahMasuk,
  required PeranPengguna? peran,
}) {
  // Saat aplikasi baru dibuka, Splash selalu tampil dulu, baik sudah login maupun belum.
  if (!splashSelesai) {
    return lokasi == Rute.splash ? null : Rute.splash;
  }

  if (!sudahMasuk) {
    return _ruteTamu.contains(lokasi) ? null : Rute.masuk;
  }

  // Sudah login tetapi peran belum diketahui: tunggu di Splash.
  if (peran == null) {
    return lokasi == Rute.splash ? null : Rute.splash;
  }

  if (lokasi == Rute.splash || _ruteTamu.contains(lokasi)) {
    return Rute.beranda;
  }

  if (peran == PeranPengguna.anggota &&
      _polaKhususPengurus.any((pola) => pola.hasMatch(lokasi))) {
    return Rute.beranda;
  }

  if (peran == PeranPengguna.pengurus &&
      _polaKhususAnggota.any((pola) => pola.hasMatch(lokasi))) {
    // Tab ketiga milik Anggota diarahkan ke padanannya untuk Pengurus.
    return lokasi == Rute.usulanSaya ? Rute.usulanMasuk : Rute.beranda;
  }

  return null;
}
