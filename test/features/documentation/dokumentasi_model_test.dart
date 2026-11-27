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

  group('DokumentasiRepository Validasi Foto Tests', () {
    test('tentukanEkstensi menormalisasi nama file dan fallback mimeType', () {
      expect(
        DokumentasiRepository.tentukanEkstensi(namaFile: 'foto.JPG'),
        equals('jpg'),
      );
      expect(
        DokumentasiRepository.tentukanEkstensi(namaFile: 'banner.WebP'),
        equals('webp'),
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
        equals(''),
      );
    });

    test('contentTypeDariEkstensi memetakan jpg, jpeg, png, dan webp dengan benar', () {
      expect(DokumentasiRepository.contentTypeDariEkstensi('jpg'), equals('image/jpeg'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('JPEG'), equals('image/jpeg'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('png'), equals('image/png'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('webp'), equals('image/webp'));
      expect(DokumentasiRepository.contentTypeDariEkstensi('WEBP'), equals('image/webp'));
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

    test('validasiFoto menolak format selain jpg, jpeg, png, webp', () {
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

    test('validasiFoto dan unggahFoto menolak berkas melebihi 5 MB', () async {
      final lebihDari5Mb = Uint8List(DokumentasiRepository.maxUkuranFotoBytes + 1);

      expect(
        () => DokumentasiRepository.validasiFoto(bytes: lebihDari5Mb, ekstensi: 'webp'),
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
          jenis: JenisDokumentasi.sebelum,
          bytes: lebihDari5Mb,
          ekstensi: 'webp',
        ),
        throwsA(
          predicate((e) => e.toString().contains('Maksimal 5 MB')),
        ),
      );
    });

    test('validasiFoto menolak berkas kosong', () {
      expect(
        () => DokumentasiRepository.validasiFoto(
          bytes: Uint8List(0),
          ekstensi: 'jpg',
        ),
        throwsException,
      );
    });
  });
}
