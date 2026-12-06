import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../services/geocoding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'input_alamat_otomatis.dart';
import 'tombol_utama.dart';

/// Lokasi kegiatan: teks alamat atau titik kumpul (wajib), dan koordinat (boleh kosong menurut ERD).
class LokasiTerpilih {
  final String teks;
  final double? lat;
  final double? lng;

  const LokasiTerpilih({
    required this.teks,
    this.lat,
    this.lng,
  });

  bool get adaKoordinat => lat != null && lng != null;
}

/// Hasil pemilihan titik di peta beserta alamat hasil reverse geocoding (jika tersedia).
class HasilPilihTitik {
  final LatLng titik;
  final String? alamat;

  const HasilPilihTitik({
    required this.titik,
    this.alamat,
  });
}

/// Wrapper kompatibilitas menuju [GeocodingService] untuk reverse geocoding Nominatim.
abstract final class NominatimGeocoding {
  static const String userAgent = GeocodingService.userAgent;
  static const Duration defaultTimeout = GeocodingService.defaultTimeout;

  static Uri buildReverseUri(double lat, double lng) =>
      GeocodingService.buildReverseUri(lat, lng);

  static String? parseAlamatDariJson(Map<String, dynamic> json) =>
      GeocodingService.parseAlamatDariJson(json);

  static Future<String?> reverseGeocode(
    LatLng titik, {
    http.Client? client,
    Duration timeout = defaultTimeout,
  }) =>
      GeocodingService.reverseGeocode(
        titik,
        client: client,
        timeout: timeout,
      );
}

/// Pusat peta saat belum ada titik: Jakarta.
const _pusatBawaan = LatLng(-6.1754, 106.8272);

const _urlUbin = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _paketAgen = 'org.pedulilingkungan.pedulilingkungan';

String _teksKoordinat(LatLng titik) =>
    '${titik.latitude.toStringAsFixed(6)}, ${titik.longitude.toStringAsFixed(6)}';

/// Membuka layar pemilih titik di peta OpenStreetMap.
/// Mengembalikan koordinat serta alamat hasil reverse geocoding, atau `null` jika dibatalkan.
Future<HasilPilihTitik?> bukaPemilihTitik(
  BuildContext context, {
  LatLng? awal,
  Future<String?> Function(LatLng)? reverseGeocode,
  Future<List<SaranAlamat>> Function(String)? cariAlamat,
}) {
  return Navigator.of(context).push<HasilPilihTitik>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => _HalamanPilihTitik(
        awal: awal,
        reverseGeocode: reverseGeocode,
        cariAlamat: cariAlamat,
      ),
    ),
  );
}

/// Komponen bersama "Pilih di peta" untuk Form Buat/Edit Event (layar 8) dan Form Ajukan Usulan (layar 11).
/// Dapat menampilkan input alamat autocomplete bawaan ([tampilkanInputTeks] = `true`) atau
/// hanya tombol/pratinjau peta ([tampilkanInputTeks] = `false`) bila form memakai [InputAlamatOtomatis] terpisah.
class PilihDiPeta extends StatefulWidget {
  final LokasiTerpilih? awal;
  final TextEditingController? controller;
  final ValueChanged<LokasiTerpilih> onBerubah;
  final Future<String?> Function(LatLng)? reverseGeocode;
  final Future<List<SaranAlamat>> Function(String)? cariAlamat;

  /// Pesan error untuk kolom teks lokasi (hanya relevan saat [tampilkanInputTeks] = `true`).
  final String? errorTeks;

  final String label;
  final String hintTeks;
  final bool enabled;
  final bool tampilkanInputTeks;

  const PilihDiPeta({
    super.key,
    this.awal,
    this.controller,
    required this.onBerubah,
    this.reverseGeocode,
    this.cariAlamat,
    this.errorTeks,
    this.label = 'Lokasi',
    this.hintTeks = 'Alamat atau titik kumpul',
    this.enabled = true,
    this.tampilkanInputTeks = true,
  });

  @override
  State<PilihDiPeta> createState() => _PilihDiPetaState();
}

class _PilihDiPetaState extends State<PilihDiPeta> {
  late final bool _kelolaControllerSendiri = widget.controller == null;
  late TextEditingController _teksController =
      widget.controller ?? TextEditingController(text: widget.awal?.teks ?? '');
  late LatLng? _titik = widget.awal?.adaKoordinat == true
      ? LatLng(widget.awal!.lat!, widget.awal!.lng!)
      : null;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null &&
        _teksController.text.isEmpty &&
        (widget.awal?.teks.isNotEmpty ?? false)) {
      _teksController.text = widget.awal!.teks;
    }
  }

  @override
  void didUpdateWidget(covariant PilihDiPeta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_kelolaControllerSendiri) {
        _teksController.dispose();
      }
      _teksController = widget.controller ??
          TextEditingController(text: widget.awal?.teks ?? '');
    }

    if (widget.awal?.lat != oldWidget.awal?.lat ||
        widget.awal?.lng != oldWidget.awal?.lng) {
      _titik = widget.awal?.adaKoordinat == true
          ? LatLng(widget.awal!.lat!, widget.awal!.lng!)
          : null;
    }
  }

  @override
  void dispose() {
    if (_kelolaControllerSendiri) {
      _teksController.dispose();
    }
    super.dispose();
  }

  void _kabari() {
    widget.onBerubah(LokasiTerpilih(
      teks: _teksController.text.trim(),
      lat: _titik?.latitude,
      lng: _titik?.longitude,
    ));
  }

  Future<void> _pilihTitik() async {
    final hasil = await bukaPemilihTitik(
      context,
      awal: _titik,
      reverseGeocode: widget.reverseGeocode,
      cariAlamat: widget.cariAlamat,
    );
    if (hasil == null || !mounted) return;

    final alamatBaru = hasil.alamat?.trim();
    setState(() {
      _titik = hasil.titik;
      if (alamatBaru != null && alamatBaru.isNotEmpty) {
        _teksController.value = TextEditingValue(
          text: alamatBaru,
          selection: TextSelection.collapsed(offset: alamatBaru.length),
        );
      }
    });
    _kabari();
  }

  void _hapusTitik() {
    setState(() => _titik = null);
    _kabari();
  }

  @override
  Widget build(BuildContext context) {
    final titik = _titik;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.tampilkanInputTeks) ...[
          InputAlamatOtomatis(
            controller: _teksController,
            enabled: widget.enabled,
            label: widget.label,
            hintTeks: widget.hintTeks,
            errorTeks: widget.errorTeks,
            onCariAlamat: widget.cariAlamat,
            onChanged: (_) => _kabari(),
            onAlamatDipilih: (alamat, lat, lng) {
              setState(() => _titik = LatLng(lat, lng));
              _kabari();
            },
          ),
          const SizedBox(height: 12),
        ],
        if (titik == null)
          OutlinedButton.icon(
            onPressed: widget.enabled ? _pilihTitik : null,
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text('Pilih di peta'),
          )
        else ...[
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.button - 1),
              child: FlutterMap(
                // Kunci baru setiap titik berubah supaya peta pratinjau berpindah ke titik itu.
                key: ValueKey(titik),
                options: MapOptions(
                  initialCenter: titik,
                  initialZoom: 16,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(urlTemplate: _urlUbin, userAgentPackageName: _paketAgen),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: titik,
                        width: 36,
                        height: 36,
                        alignment: Alignment.topCenter,
                        child: const Icon(Icons.location_on, size: 36, color: AppColors.brick),
                      ),
                    ],
                  ),
                  const SimpleAttributionWidget(source: Text('OpenStreetMap')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text('Titik: ${_teksKoordinat(titik)}', style: AppTextStyles.bodySmall),
              ),
              TextButton(
                onPressed: widget.enabled ? _pilihTitik : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.forest),
                child: const Text('Ubah'),
              ),
              TextButton(
                onPressed: widget.enabled ? _hapusTitik : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.brick),
                child: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Layar penuh untuk menandai titik: geser/ketuk peta atau cari cepat alamat di bagian atas.
class _HalamanPilihTitik extends StatefulWidget {
  final LatLng? awal;
  final Future<String?> Function(LatLng)? reverseGeocode;
  final Future<List<SaranAlamat>> Function(String)? cariAlamat;

  const _HalamanPilihTitik({
    this.awal,
    this.reverseGeocode,
    this.cariAlamat,
  });

  @override
  State<_HalamanPilihTitik> createState() => _HalamanPilihTitikState();
}

class _HalamanPilihTitikState extends State<_HalamanPilihTitik> {
  static const double _minZoom = 5.0;
  static const double _maxZoom = 19.0;

  final _peta = MapController();
  final _cariController = TextEditingController();
  late LatLng _pusat = widget.awal ?? _pusatBawaan;
  late double _zoom = widget.awal != null ? 16.0 : 12.0;

  Timer? _debounceTimer;
  int _urutanPermintaan = 0;
  bool _memuatAlamat = false;
  String? _alamatTerdeteksi;

  @override
  void initState() {
    super.initState();
    _ambilAlamat(_pusat);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _cariController.dispose();
    _peta.dispose();
    super.dispose();
  }

  bool _samaKoordinat(LatLng a, LatLng b) {
    return (a.latitude - b.latitude).abs() < 1e-6 &&
        (a.longitude - b.longitude).abs() < 1e-6;
  }

  void _jadwalkanAmbilAlamat(LatLng titik) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _ambilAlamat(titik);
    });
  }

  Future<void> _ambilAlamat(LatLng titik) async {
    final seq = ++_urutanPermintaan;
    if (mounted) {
      setState(() => _memuatAlamat = true);
    }

    final fn = widget.reverseGeocode ?? GeocodingService.reverseGeocode;
    final alamat = await fn(titik);

    if (!mounted || seq != _urutanPermintaan) return;
    setState(() {
      _memuatAlamat = false;
      _alamatTerdeteksi = alamat;
    });
  }

  void _pilihHasilPencarian(String alamat, double lat, double lng) {
    _debounceTimer?.cancel();
    _urutanPermintaan++;
    final target = LatLng(lat, lng);
    setState(() {
      _pusat = target;
      _zoom = 16.0;
      _memuatAlamat = false;
      _alamatTerdeteksi = alamat;
    });
    _peta.move(target, 16.0);
  }

  void _ubahZoom(double delta) {
    final targetZoom = (_zoom + delta).clamp(_minZoom, _maxZoom);
    _peta.move(_pusat, targetZoom);
  }

  @override
  Widget build(BuildContext context) {
    final bisaZoomIn = _zoom < _maxZoom;
    final bisaZoomOut = _zoom > _minZoom;

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih di peta')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _peta,
            options: MapOptions(
              initialCenter: _pusat,
              initialZoom: _zoom,
              minZoom: _minZoom,
              maxZoom: _maxZoom,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
              onPositionChanged: (camera, _) {
                final posisiBerubah = !_samaKoordinat(_pusat, camera.center);
                setState(() {
                  _pusat = camera.center;
                  _zoom = camera.zoom;
                  if (posisiBerubah) {
                    _memuatAlamat = true;
                  }
                });
                if (posisiBerubah) {
                  _jadwalkanAmbilAlamat(camera.center);
                }
              },
              // Mengetuk peta memindahkan titik ke tempat yang diketuk.
              onTap: (_, titik) {
                setState(() {
                  _pusat = titik;
                  _memuatAlamat = true;
                });
                _peta.move(titik, _peta.camera.zoom);
                _jadwalkanAmbilAlamat(titik);
              },
            ),
            children: [
              TileLayer(urlTemplate: _urlUbin, userAgentPackageName: _paketAgen),
              const SimpleAttributionWidget(source: Text('OpenStreetMap')),
            ],
          ),
          // Penanda tetap di tengah; ujung bawah ikon tepat di titik pusat peta.
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -20),
                child: const Icon(Icons.location_on, size: 40, color: AppColors.brick),
              ),
            ),
          ),
          // Kolom pencarian cepat alamat di bagian atas peta
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InputAlamatOtomatis(
                  controller: _cariController,
                  label: null,
                  hintTeks: 'Cari alamat atau tempat, lalu pilih saran...',
                  prefixIcon: Icons.search,
                  onCariAlamat: widget.cariAlamat,
                  onAlamatDipilih: _pilihHasilPencarian,
                ),
              ],
            ),
          ),
          // Tombol kontrol zoom (+) dan (-) di sudut kanan bawah peta.
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bone.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: bisaZoomIn ? () => _ubahZoom(1.0) : null,
                    tooltip: 'Perbesar',
                    icon: Icon(
                      Icons.add,
                      color: bisaZoomIn ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.3),
                  ),
                  IconButton(
                    onPressed: bisaZoomOut ? () => _ubahZoom(-1.0) : null,
                    tooltip: 'Perkecil',
                    icon: Icon(
                      Icons.remove,
                      color: bisaZoomOut ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: AppColors.bone,
        shape: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.3))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LOKASI TERDETEKSI',
                  style: AppTextStyles.labelStamp.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cardTint,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_memuatAlamat)
                        Row(
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.forest,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Mencari alamat lokasi...',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (_alamatTerdeteksi != null)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.place_outlined,
                                size: 16,
                                color: AppColors.forest,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _alamatTerdeteksi!,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            const Icon(
                              Icons.my_location,
                              size: 16,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Alamat tidak ditemukan, gunakan koordinat titik.',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Koordinat: ${_teksKoordinat(_pusat)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TombolUtama(
                  label: 'Gunakan titik ini',
                  ikonAwal: Icons.check,
                  onPressed: () => Navigator.of(context).pop(
                    HasilPilihTitik(
                      titik: _pusat,
                      alamat: _alamatTerdeteksi,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
