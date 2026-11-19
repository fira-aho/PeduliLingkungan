import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/core/router/aturan_akses.dart';
import 'package:pedulilingkungan/features/auth/models/peran_pengguna.dart';

void main() {
  String? arah(
    String lokasi, {
    bool splashSelesai = true,
    bool sudahMasuk = true,
    PeranPengguna? peran,
  }) =>
      tentukanRedirect(
        lokasi: lokasi,
        splashSelesai: splashSelesai,
        sudahMasuk: sudahMasuk,
        peran: peran,
      );

  group('Splash belum selesai tampil', () {
    test('tetap di Splash, baik sudah login maupun belum', () {
      expect(arah(Rute.splash, splashSelesai: false, sudahMasuk: false), isNull);
      expect(
        arah(Rute.splash, splashSelesai: false, peran: PeranPengguna.anggota),
        isNull,
      );
    });

    test('rute lain diarahkan ke Splash', () {
      expect(arah(Rute.masuk, splashSelesai: false, sudahMasuk: false), Rute.splash);
      expect(
        arah(Rute.beranda, splashSelesai: false, peran: PeranPengguna.pengurus),
        Rute.splash,
      );
    });
  });

  group('Belum login', () {
    test('diarahkan ke Masuk dari mana pun', () {
      expect(arah(Rute.splash, sudahMasuk: false), Rute.masuk);
      expect(arah(Rute.beranda, sudahMasuk: false), Rute.masuk);
      expect(arah(Rute.usulanMasuk, sudahMasuk: false), Rute.masuk);
    });

    test('boleh membuka Masuk dan Daftar', () {
      expect(arah(Rute.masuk, sudahMasuk: false), isNull);
      expect(arah(Rute.daftar, sudahMasuk: false), isNull);
    });
  });

  group('Sudah login, profil belum termuat', () {
    test('menunggu di Splash', () {
      expect(arah(Rute.splash), isNull);
      expect(arah(Rute.beranda), Rute.splash);
      expect(arah(Rute.masuk), Rute.splash);
    });
  });

  group('Anggota', () {
    const peran = PeranPengguna.anggota;

    test('dari Splash, Masuk, atau Daftar diarahkan ke Beranda', () {
      expect(arah(Rute.splash, peran: peran), Rute.beranda);
      expect(arah(Rute.masuk, peran: peran), Rute.beranda);
      expect(arah(Rute.daftar, peran: peran), Rute.beranda);
    });

    test('boleh membuka layar Anggota dan layar bersama', () {
      for (final lokasi in [
        Rute.beranda,
        Rute.event,
        Rute.detailEvent('abc'),
        Rute.usulanSaya,
        Rute.ajukanUsulan,
        Rute.notifikasi,
        Rute.profil,
        Rute.gantiPassword,
      ]) {
        expect(arah(lokasi, peran: peran), isNull, reason: lokasi);
      }
    });

    test('tidak boleh membuka layar Pengurus dan Admin (FR-19)', () {
      for (final lokasi in [
        Rute.usulanMasuk,
        '${Rute.usulanMasuk}/abc',
        '${Rute.usulanMasuk}/abc/setujui',
        Rute.buatEvent,
        '${Rute.detailEvent('abc')}/ubah',
        Rute.kelolaPengguna,
      ]) {
        expect(arah(lokasi, peran: peran), Rute.beranda, reason: lokasi);
      }
    });
  });

  // Admin memakai hak Pengurus, jadi aturan Pengurus berlaku juga untuknya.
  for (final peran in [PeranPengguna.pengurus, PeranPengguna.admin]) {
    group('${peran.name} (hak Pengurus)', () {
      test('boleh membuka layar Pengurus dan layar bersama', () {
        for (final lokasi in [
          Rute.beranda,
          Rute.event,
          Rute.buatEvent,
          '${Rute.detailEvent('abc')}/ubah',
          Rute.usulanMasuk,
          '${Rute.usulanMasuk}/abc',
          Rute.notifikasi,
          Rute.profil,
          Rute.gantiPassword,
        ]) {
          expect(arah(lokasi, peran: peran), isNull, reason: lokasi);
        }
      });

      test('tab Usulan milik Anggota diarahkan ke Usulan Masuk', () {
        expect(arah(Rute.usulanSaya, peran: peran), Rute.usulanMasuk);
      });

      test('layar khusus Anggota diarahkan ke Beranda', () {
        expect(arah(Rute.ajukanUsulan, peran: peran), Rute.beranda);
      });
    });
  }

  group('Kelola Pengguna (layar 26)', () {
    test('hanya Admin yang boleh membuka', () {
      expect(arah(Rute.kelolaPengguna, peran: PeranPengguna.admin), isNull);
      expect(arah(Rute.kelolaPengguna, peran: PeranPengguna.pengurus), Rute.beranda);
      expect(arah(Rute.kelolaPengguna, peran: PeranPengguna.anggota), Rute.beranda);
    });
  });
}
