import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/features/notifications/models/notifikasi_model.dart';

void main() {
  group('NotifikasiModel Tests', () {
    test('fromJson memetakan data dengan benar', () {
      final json = {
        'id': 'notif-1',
        'user_id': 'user-1',
        'event_id': 'event-1',
        'usulan_id': null,
        'foto_id': null,
        'jenis': 'panitia_ditunjuk',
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

    test('JenisNotifikasi label and kode test', () {
      expect(JenisNotifikasi.usulanBaru.label, equals('Usulan Masuk'));
      expect(JenisNotifikasi.panitiaDitunjuk.label, equals('Tugas Panitia'));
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
