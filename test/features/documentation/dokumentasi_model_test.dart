import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/features/documentation/models/dokumentasi_model.dart';

void main() {
  group('DokumentasiModel Tests', () {
    test('fromJson memetakan data dokumentasi dan status dengan benar', () {
      final json = {
        'id': 'doc-1',
        'event_id': 'event-10',
        'diunggah_oleh': 'user-10',
        'jenis': 'sebelum',
        'foto_url': 'event-10/before.jpg',
        'status': 'menunggu',
        'alasan_penolakan': null,
        'dibuat_pada': DateTime.now().toIso8601String(),
      };

      final doc = DokumentasiModel.fromJson(json);

      expect(doc.id, equals('doc-1'));
      expect(doc.jenis, equals(JenisDokumentasi.sebelum));
      expect(doc.status, equals(StatusFotoDokumentasi.menunggu));
      expect(doc.fotoUrl, equals('event-10/before.jpg'));
      expect(doc.alasanPenolakan, isNull);
    });

    test('StatusFotoDokumentasi label and properties', () {
      expect(StatusFotoDokumentasi.menunggu.label, equals('Menunggu Persetujuan'));
      expect(StatusFotoDokumentasi.disetujui.label, equals('Disetujui'));
      expect(StatusFotoDokumentasi.ditolak.label, equals('Ditolak'));
    });
  });
}
