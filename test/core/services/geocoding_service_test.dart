import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pedulilingkungan/core/services/geocoding_service.dart';

void main() {
  group('GeocodingService Forward Geocoding Tests', () {
    test('buildSearchUri membentuk parameter Nominatim Indonesia dengan limit 5', () {
      final uri = GeocodingService.buildSearchUri('Taman Menteng Jakarta');

      expect(uri.scheme, equals('https'));
      expect(uri.host, equals('nominatim.openstreetmap.org'));
      expect(uri.path, equals('/search'));
      expect(uri.queryParameters['q'], equals('Taman Menteng Jakarta'));
      expect(uri.queryParameters['format'], equals('jsonv2'));
      expect(uri.queryParameters['addressdetails'], equals('1'));
      expect(uri.queryParameters['limit'], equals('5'));
      expect(uri.queryParameters['accept-language'], equals('id'));
      expect(uri.queryParameters['countrycodes'], equals('id'));
    });

    test('buildHeaders menyertakan User-Agent hanya saat non-web', () {
      final nonWeb = GeocodingService.buildHeaders(isWeb: false);
      expect(nonWeb['Accept'], equals('application/json'));
      expect(nonWeb['User-Agent'], equals('PeduliLingkunganApp/1.0'));

      final web = GeocodingService.buildHeaders(isWeb: true);
      expect(web['Accept'], equals('application/json'));
      expect(web.containsKey('User-Agent'), isFalse);
    });

    test('parseHasilPencarianJson memetakan display_name, lat, dan lon serta melewati item tidak valid', () {
      final raw = [
        {
          'display_name': 'Taman Menteng, Menteng, Jakarta Pusat, Indonesia',
          'lat': '-6.1964521',
          'lon': '106.8293456',
        },
        {
          'display_name': '',
          'lat': '-6.2',
          'lon': '106.8',
        },
        {
          'display_name': 'Tanpa Koordinat',
          'lat': 'invalid',
          'lon': '106.8',
        },
        {
          'display_name': 'Taman Suropati, Menteng, Jakarta Pusat',
          'lat': -6.1994,
          'lon': 106.8326,
        },
      ];

      final hasil = GeocodingService.parseHasilPencarianJson(raw);

      expect(hasil.length, equals(2));
      expect(hasil[0].alamat, equals('Taman Menteng, Menteng, Jakarta Pusat, Indonesia'));
      expect(hasil[0].lat, closeTo(-6.1964521, 1e-6));
      expect(hasil[0].lng, closeTo(106.8293456, 1e-6));
      expect(hasil[1].alamat, equals('Taman Suropati, Menteng, Jakarta Pusat'));
      expect(hasil[1].lat, closeTo(-6.1994, 1e-6));
      expect(hasil[1].lng, closeTo(106.8326, 1e-6));
    });

    test('cariAlamat memanggil Nominatim dan mengembalikan list SaranAlamat pada respons 200', () async {
      int hitCount = 0;
      Uri? capturedUri;

      final client = MockClient((request) async {
        hitCount++;
        capturedUri = request.url;
        return http.Response(
          jsonEncode([
            {
              'display_name': 'Monumen Nasional, Gambir, Jakarta Pusat',
              'lat': '-6.1753924',
              'lon': '106.8271528',
            },
          ]),
          200,
        );
      });

      final hasil = await GeocodingService.cariAlamat(
        'Monas',
        client: client,
      );

      expect(hitCount, equals(1));
      expect(capturedUri?.queryParameters['countrycodes'], equals('id'));
      expect(hasil.length, equals(1));
      expect(hasil.first.alamat, equals('Monumen Nasional, Gambir, Jakarta Pusat'));
      expect(hasil.first.lat, closeTo(-6.1753924, 1e-6));
      expect(hasil.first.lng, closeTo(106.8271528, 1e-6));
    });

    test('cariAlamat mengembalikan list kosong saat query kosong, error HTTP, atau offline', () async {
      bool dipanggil = false;
      final client = MockClient((_) async {
        dipanggil = true;
        return http.Response('[]', 200);
      });

      expect(await GeocodingService.cariAlamat('   ', client: client), isEmpty);
      expect(dipanggil, isFalse);

      final clientError = MockClient((_) async => http.Response('Error', 500));
      expect(await GeocodingService.cariAlamat('Monas', client: clientError), isEmpty);

      final clientException = MockClient((_) async => throw Exception('Offline'));
      expect(await GeocodingService.cariAlamat('Monas', client: clientException), isEmpty);
    });
  });
}
