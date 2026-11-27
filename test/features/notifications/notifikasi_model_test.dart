import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/features/notifications/models/notifikasi_model.dart';

void main() {
  group('NotifikasiModel Tests', () {
    test('fromJson memetakan data dengan benar sesuai kode Migrasi 06', () {
      final json = {
        'id': 'notif-1',
        'user_id': 'user-1',
        'event_id': 'event-1',
        'usulan_id': null,
        'jenis': 'ditunjuk_panitia',
        'judul': 'Ditunjuk sebagai Bendahara',
        'isi': 'Kamu ditugaskan sebagai bendahara pada event Bersih Pantai',
        'dibaca': false,
        'dibuat_pada': DateTime.now().toIso8601String(),
      };

      final notif = NotifikasiModel.fromJson(json);

      expect(notif.id, equals('notif-1'));
      expect(notif.jenis, equals(JenisNotifikasi.panitiaDitunjuk));
      expect(notif.judul, equals('Ditunjuk sebagai Bendahara'));
      expect(notif.dibaca, isFalse);
    });

    test('JenisNotifikasi.fromKode mengenali usulan_masuk, ditunjuk_panitia, dan panitia_diganti', () {
      expect(JenisNotifikasi.fromKode('usulan_masuk'), equals(JenisNotifikasi.usulanBaru));
      expect(JenisNotifikasi.fromKode('ditunjuk_panitia'), equals(JenisNotifikasi.panitiaDitunjuk));
      expect(JenisNotifikasi.fromKode('panitia_diganti'), equals(JenisNotifikasi.panitiaDiganti));
      expect(JenisNotifikasi.fromKode('usulan_disetujui'), equals(JenisNotifikasi.usulanDisetujui));
      expect(JenisNotifikasi.fromKode('usulan_ditolak'), equals(JenisNotifikasi.usulanDitolak));
      expect(JenisNotifikasi.fromKode('kode_tidak_dikenal'), equals(JenisNotifikasi.lainnya));
    });

    test('JenisNotifikasi label dan kode sesuai Migrasi 06', () {
      expect(JenisNotifikasi.usulanBaru.kode, equals('usulan_masuk'));
      expect(JenisNotifikasi.usulanBaru.label, equals('Usulan Masuk'));
      expect(JenisNotifikasi.panitiaDitunjuk.kode, equals('ditunjuk_panitia'));
      expect(JenisNotifikasi.panitiaDitunjuk.label, equals('Tugas Panitia'));
      expect(JenisNotifikasi.panitiaDiganti.kode, equals('panitia_diganti'));
      expect(JenisNotifikasi.panitiaDiganti.label, equals('Panitia Diganti'));
      expect(JenisNotifikasi.fotoMenunggu.label, equals('Foto Menunggu'));
      expect(JenisNotifikasi.pengumuman.label, equals('Pengumuman'));
      expect(JenisNotifikasi.pengingatH1.label, equals('Pengingat Event'));
    });

    test('copyWith dapat mengubah status dibaca', () {
      final notif = NotifikasiModel(
        id: '1',
        userId: 'u1',
        jenis: JenisNotifikasi.pengumuman,
        judul: 'Pemberitahuan',
        isi: 'Isi pemberitahuan',
        dibaca: false,
        dibuatPada: DateTime.now(),
      );

      final dibaca = notif.copyWith(dibaca: true);
      expect(dibaca.dibaca, isTrue);
    });
  });
}
