import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Satu item hasil pencarian alamat (forward geocoding) dari Nominatim.
class SaranAlamat {
  final String alamat;
  final double lat;
  final double lng;

  const SaranAlamat({
    required this.alamat,
    required this.lat,
    required this.lng,
  });
}

/// Layanan geocoding OpenStreetMap Nominatim (forward & reverse geocoding).
abstract final class GeocodingService {
  static const String userAgent = 'PeduliLingkunganApp/1.0';
  static const Duration defaultTimeout = Duration(seconds: 6);

  /// Header HTTP aman untuk Web dan Mobile/Desktop.
  /// Pada Flutter Web (`kIsWeb`), header `User-Agent` dihilangkan agar tidak ditolak CORS.
  static Map<String, String> buildHeaders({bool? isWeb}) {
    final onWeb = isWeb ?? kIsWeb;
    return {
      'Accept': 'application/json',
      if (!onWeb) 'User-Agent': userAgent,
    };
  }

  /// Membentuk URI endpoint Nominatim forward geocoding (pencarian alamat di Indonesia).
  static Uri buildSearchUri(String query) {
    return Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=${Uri.encodeQueryComponent(query)}'
      '&format=jsonv2&addressdetails=1&limit=5&accept-language=id&countrycodes=id',
    );
  }

  /// Membentuk URI endpoint Nominatim reverse geocoding berbahasa Indonesia.
  static Uri buildReverseUri(double lat, double lng) {
    return Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?format=jsonv2&lat=$lat&lon=$lng&accept-language=id',
    );
  }

  /// Mengubah respons JSON array dari `/search` Nominatim menjadi daftar [SaranAlamat].
  static List<SaranAlamat> parseHasilPencarianJson(List<dynamic> rawList) {
    final hasil = <SaranAlamat>[];
    for (final item in rawList) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final alamat = (map['display_name'] as String?)?.trim();
      final lat = double.tryParse((map['lat'] ?? '').toString());
      final lng = double.tryParse((map['lon'] ?? '').toString());
      if (alamat == null || alamat.isEmpty || lat == null || lng == null) {
        continue;
      }
      hasil.add(SaranAlamat(alamat: alamat, lat: lat, lng: lng));
      if (hasil.length >= 5) break;
    }
    return hasil;
  }

  /// Mengubah JSON respons `/reverse` Nominatim menjadi ringkasan alamat yang ringkas dan mudah dibaca.
  static String? parseAlamatDariJson(Map<String, dynamic> json) {
    final addressRaw = json['address'];
    final bagian = <String>[];

    void tambah(String? nilai) {
      final teks = nilai?.trim();
      if (teks == null || teks.isEmpty) return;
      final sudahAda = bagian.any((b) => b.toLowerCase() == teks.toLowerCase());
      if (!sudahAda) {
        bagian.add(teks);
      }
    }

    if (addressRaw is Map) {
      final addr = Map<String, dynamic>.from(addressRaw);
      final jalan = _ambilPertama(addr, const [
            'road',
            'pedestrian',
            'footway',
            'path',
            'amenity',
            'building',
            'park',
            'leisure',
          ]) ??
          (json['name'] as String?);
      final kelurahan = _ambilPertama(addr, const [
        'village',
        'suburb',
        'neighbourhood',
        'quarter',
        'hamlet',
      ]);
      final kecamatan = _ambilPertama(addr, const [
        'city_district',
        'district',
        'subdistrict',
      ]);
      final kota = _ambilPertama(addr, const [
        'city',
        'town',
        'municipality',
        'county',
        'state_district',
      ]);

      tambah(jalan);
      tambah(kelurahan);
      tambah(kecamatan);
      tambah(kota);

      if (bagian.length < 2) {
        tambah(addr['state'] as String?);
      }
    }

    if (bagian.length >= 2) {
      return bagian.join(', ');
    }

    final displayName = (json['display_name'] as String?)?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }

    if (bagian.isNotEmpty) {
      return bagian.join(', ');
    }

    return null;
  }

  static String? _ambilPertama(Map<String, dynamic> map, List<String> kunci) {
    for (final k in kunci) {
      final val = map[k];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    return null;
  }

  /// Mencari saran alamat di Indonesia berdasarkan kata kunci [query] (forward geocoding).
  /// Mengembalikan list kosong secara aman bila offline, timeout, atau respons tidak valid.
  static Future<List<SaranAlamat>> cariAlamat(
    String query, {
    http.Client? client,
    Duration timeout = defaultTimeout,
    bool? isWeb,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final internalClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(
            buildSearchUri(trimmed),
            headers: buildHeaders(isWeb: isWeb),
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        return const [];
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return const [];
      }
      return parseHasilPencarianJson(decoded);
    } catch (_) {
      return const [];
    } finally {
      if (internalClient) {
        httpClient.close();
      }
    }
  }

  /// Mengambil alamat dari koordinat [titik] via Nominatim (reverse geocoding).
  /// Mengembalikan `null` secara aman bila offline, timeout, atau respons tidak valid.
  static Future<String?> reverseGeocode(
    LatLng titik, {
    http.Client? client,
    Duration timeout = defaultTimeout,
    bool? isWeb,
  }) async {
    final internalClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(
            buildReverseUri(titik.latitude, titik.longitude),
            headers: buildHeaders(isWeb: isWeb),
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return parseAlamatDariJson(decoded);
    } catch (_) {
      return null;
    } finally {
      if (internalClient) {
        httpClient.close();
      }
    }
  }
}
