import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/features/documentation/data/dokumentasi_repository.dart';
import 'package:pedulilingkungan/features/documentation/models/dokumentasi_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('DokumentasiModel Tests', () {
    test('fromJson memetakan data dokumentasi dan status dengan benar', () {
      final json = {
        'id': 'doc-1',
        'event_id': 'event-10',
        'diunggah_oleh': 'user-10',
        'jenis': 'sebelum',
        'foto_url': 'event-10/user-10/before.jpg',
        'status': 'menunggu',
        'alasan_penolakan': null,
        'dibuat_pada': DateTime.now().toIso8601String(),
        'profiles': {'nama_lengkap': 'Rudi Hartono'},
      };

      final doc = DokumentasiModel.fromJson(json);

      expect(doc.id, equals('doc-1'));
      expect(doc.jenis, equals(JenisDokumentasi.sebelum));
      expect(doc.jenis.isPdf, isFalse);
      expect(doc.status, equals(StatusFotoDokumentasi.menunggu));
      expect(doc.fotoUrl, equals('event-10/user-10/before.jpg'));
      expect(doc.namaFile, equals('before.jpg'));
      expect(doc.namaPengunggah, equals('Rudi Hartono'));
      expect(doc.alasanPenolakan, isNull);
    });

    test('fromJson dan enum mendukung JenisDokumentasi.laporan (PDF)', () {
      expect(JenisDokumentasi.laporan.kode, equals('laporan'));
      expect(JenisDokumentasi.laporan.label, equals('Laporan Tertulis'));
      expect(JenisDokumentasi.laporan.isPdf, isTrue);
      expect(JenisDokumentasi.fromKode('laporan'), equals(JenisDokumentasi.laporan));

      final json = {
        'id': 'doc-pdf-1',
        'event_id': 'event-10',
        'diunggah_oleh': 'user-11',
        'jenis': 'laporan',
        'foto_url': 'event-10/user-11/laporan_12345.pdf',
        'status': 'disetujui',
        'alasan_penolakan': null,
        'dibuat_pada': DateTime.now().toIso8601String(),
      };

      final doc = DokumentasiModel.fromJson(json);
      expect(doc.jenis, equals(JenisDokumentasi.laporan));
      expect(doc.jenis.isPdf, isTrue);
      expect(doc.status, equals(StatusFotoDokumentasi.disetujui));
      expect(doc.namaFile, equals('laporan_12345.pdf'));
    });

    test('StatusFotoDokumentasi label and properties', () {
      expect(StatusFotoDokumentasi.menunggu.label, equals('Menunggu Persetujuan'));
      expect(StatusFotoDokumentasi.disetujui.label, equals('Disetujui'));
      expect(StatusFotoDokumentasi.ditolak.label, equals('Ditolak'));
    });
  });

  group('DokumentasiRepository Validasi Foto & PDF Tests', () {
    test('tentukanEkstensi menormalisasi nama file dan fallback mimeType termasuk PDF', () {
      expect(
        DokumentasiRepository.tentukanEkstensi(namaFile: 'foto.JPG'),
        equals('jpg'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(namaFile: 'banner.WebP'),
        equals('webp'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(namaFile: 'Laporan_Kegiatan.PDF'),
        equals('pdf'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(
          namaFile: 'blob_tanpa_ekstensi',
          mimeType: 'image/webp',
        ),
        equals('webp'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(
          namaFile: 'blob_tanpa_ekstensi',
          mimeType: 'image/png',
        ),
        equals('png'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(
          namaFile: 'blob_tanpa_ekstensi',
          mimeType: 'application/pdf',
        ),
        equals('pdf'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(
          namaFile: 'blob_tanpa_ekstensi',
          mimeType: 'image/gif',
        ),
        equals(''),
      );
    });

    test('contentTypeDariEkstensi memetakan jpg, jpeg, png, webp, dan pdf dengan benar', () {
      expect(DokumentasiRepository.contentTypeDariEkstensi('jpg'), equals('image/jpeg'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('JPEG'), equals('image/jpeg'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('png'), equals('image/png'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('webp'), equals('image/webp'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('WEBP'), equals('image/webp'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('pdf'), equals('application/pdf'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('PDF'), equals('application/pdf'));
      expect(
        () => DokumentasiRepository.contentTypeDariEkstensi('gif'),
        throwsException,
      );
    });

    test('validasiFoto menerima format diizinkan sampai batas tepat 5 MB', () {
      final batasBytes = Uint8List(DokumentasiRepository.maxUkuranFotoBytes);
      for (final ext in ['jpg', 'jpeg', 'png', 'webp', 'JPG', 'WEBP']) {
        expect(
          () => DokumentasiRepository.validasiFoto(bytes: batasBytes, ekstensi: ext),
          returnsNormally,
        );
      }
    });

    test('validasiFoto menolak format selain jpg, jpeg, png, webp termasuk pdf', () {
      final bytesKecil = Uint8List.fromList([1, 2, 3]);
      for (final ext in ['', 'gif', 'heic', 'pdf', 'svg']) {
        expect(
          () => DokumentasiRepository.validasiFoto(bytes: bytesKecil, ekstensi: ext),
          throwsA(
            predicate(
              (e) => e.toString().contains('Format foto tidak didukung'),
            ),
          ),
        );
      }
    });

    test('validasiPdf menerima PDF hingga 5 MB dan menolak format lain atau > 5 MB', () async {
      final batasBytes = Uint8List(DokumentasiRepository.maxUkuranBerkasBytes);
      expect(
        () => DokumentasiRepository.validasiPdf(bytes: batasBytes, ekstensi: 'PDF'),
        returnsNormally,
      );

      final bytesKecil = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
      for (final ext in ['', 'jpg', 'png', 'docx', 'txt']) {
        expect(
          () => DokumentasiRepository.validasiPdf(bytes: bytesKecil, ekstensi: ext),
          throwsA(
            predicate((e) => e.toString().contains('Gunakan file PDF')),
          ),
        );
      }

      final lebihDari5Mb = Uint8List(DokumentasiRepository.maxUkuranBerkasBytes + 1);
      expect(
        () => DokumentasiRepository.validasiPdf(bytes: lebihDari5Mb, ekstensi: 'pdf'),
        throwsA(
          predicate((e) => e.toString().contains('Maksimal 5 MB')),
        ),
      );

      final repo = DokumentasiRepository(
        client: SupabaseClient('https://example.supabase.co', 'dummy-key'),
      );

      await expectLater(
        repo.unggahFoto(
          eventId: 'event-1',
          jenis: JenisDokumentasi.laporan,
          bytes: lebihDari5Mb,
          ekstensi: 'pdf',
        ),
        throwsA(
          predicate((e) => e.toString().contains('Maksimal 5 MB')),
        ),
      );

      await expectLater(
        repo.unggahFoto(
          eventId: 'event-1',
          jenis: JenisDokumentasi.laporan,
          bytes: bytesKecil,
          ekstensi: 'jpg',
        ),
        throwsA(
          predicate((e) => e.toString().contains('Gunakan file PDF')),
        ),
      );
    });

    test('validasiFoto dan validasiPdf menolak berkas kosong', () {
      expect(
        () => DokumentasiRepository.validasiFoto(
          bytes: Uint8List(0),
          ekstensi: 'jpg',
        ),
        throwsException,
      );
      expect(
        () => DokumentasiRepository.validasiPdf(
          bytes: Uint8List(0),
          ekstensi: 'pdf',
        ),
        throwsException,
      );
    });
  });
}
