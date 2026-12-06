import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:pedulilingkungan/core/theme/app_theme.dart';
import 'package:pedulilingkungan/core/widgets/pilih_di_peta.dart';

void main() {
  group('NominatimGeocoding Tests', () {
    test('buildReverseUri membentuk URL Nominatim jsonv2 berbahasa Indonesia', () {
      final uri = NominatimGeocoding.buildReverseUri(-6.1754, 106.8272);

      expect(uri.scheme, equals('https'));
      expect(uri.host, equals('nominatim.openstreetmap.org'));
      expect(uri.path, equals('/reverse'));
      expect(uri.queryParameters['format'], equals('jsonv2'));
      expect(uri.queryParameters['lat'], equals('-6.1754'));
      expect(uri.queryParameters['lon'], equals('106.8272'));
      expect(uri.queryParameters['accept-language'], equals('id'));
    });

    test('parseAlamatDariJson menyusun ringkasan jalan-kelurahan-kecamatan-kota tanpa duplikat', () {
      final json = {
        'display_name': 'Jalan Medan Merdeka Barat, Gambir, Jakarta Pusat, DKI Jakarta, Indonesia',
        'address': {
          'road': 'Jalan Medan Merdeka Barat',
          'suburb': 'Gambir',
          'city_district': 'Gambir',
          'city': 'Jakarta Pusat',
          'state': 'DKI Jakarta',
        },
      };

      final alamat = NominatimGeocoding.parseAlamatDariJson(json);
      expect(alamat, equals('Jalan Medan Merdeka Barat, Gambir, Jakarta Pusat'));
    });

    test('parseAlamatDariJson fallback ke display_name saat field address minim atau kosong', () {
      final json = {
        'display_name': 'Taman Suropati, Menteng, Jakarta Pusat',
        'address': {'country': 'Indonesia'},
      };

      expect(
        NominatimGeocoding.parseAlamatDariJson(json),
        equals('Taman Suropati, Menteng, Jakarta Pusat'),
      );
      expect(NominatimGeocoding.parseAlamatDariJson({}), isNull);
    });

    test('reverseGeocode mengirim header User-Agent dan memetakan respons 200', () async {
      String? capturedUserAgent;
      Uri? capturedUri;

      final client = MockClient((request) async {
        capturedUserAgent = request.headers['User-Agent'];
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'display_name': 'Jl. Sudirman, Karet Semanggi, Jakarta Selatan',
            'address': {
              'road': 'Jl. Sudirman',
              'village': 'Karet Semanggi',
              'city': 'Jakarta Selatan',
            },
          }),
          200,
        );
      });

      final hasil = await NominatimGeocoding.reverseGeocode(
        const LatLng(-6.22, 106.81),
        client: client,
      );

      expect(capturedUserAgent, equals('PeduliLingkunganApp/1.0'));
      expect(capturedUri?.queryParameters['accept-language'], equals('id'));
      expect(hasil, equals('Jl. Sudirman, Karet Semanggi, Jakarta Selatan'));
    });

    test('reverseGeocode mengembalikan null secara aman saat server error atau offline', () async {
      final clientError = MockClient((_) async => http.Response('Forbidden', 403));
      expect(
        await NominatimGeocoding.reverseGeocode(
          const LatLng(-6.22, 106.81),
          client: clientError,
        ),
        isNull,
      );

      final clientException = MockClient((_) async => throw Exception('Offline'));
      expect(
        await NominatimGeocoding.reverseGeocode(
          const LatLng(-6.22, 106.81),
          client: clientException,
        ),
        isNull,
      );
    });
  });

  group('PilihDiPeta Widget Integration Tests', () {
    testWidgets('memilih titik peta mengisi TextEditingController dan tetap bisa diedit manual',
        (tester) async {
      final lokasiController = TextEditingController();
      LokasiTerpilih? terakhir;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: PilihDiPeta(
                controller: lokasiController,
                onBerubah: (val) => terakhir = val,
                reverseGeocode: (_) async => 'Jl. Raya Bogor, Kramat Jati, Jakarta Timur',
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pilih di peta'));
      await tester.pumpAndSettle();

      expect(find.text('Jl. Raya Bogor, Kramat Jati, Jakarta Timur'), findsOneWidget);

      await tester.tap(find.text('Gunakan titik ini'));
      await tester.pumpAndSettle();

      expect(lokasiController.text, equals('Jl. Raya Bogor, Kramat Jati, Jakarta Timur'));
      expect(terakhir?.teks, equals('Jl. Raya Bogor, Kramat Jati, Jakarta Timur'));
      expect(terakhir?.adaKoordinat, isTrue);

      // Pastikan pengguna tetap bisa mengedit alamat untuk menambahkan patokan
      await tester.enterText(
        find.byType(TextField),
        'Jl. Raya Bogor, Kramat Jati, Jakarta Timur (Depan Pasar Induk)',
      );
      await tester.pump();

      expect(
        terakhir?.teks,
        equals('Jl. Raya Bogor, Kramat Jati, Jakarta Timur (Depan Pasar Induk)'),
      );
      lokasiController.dispose();
    });
  });
}
