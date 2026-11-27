import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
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

/// Pusat peta saat belum ada titik: Jakarta.
const _pusatBawaan = LatLng(-6.1754, 106.8272);

const _urlUbin = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _paketAgen = 'org.pedulilingkungan.pedulilingkungan';

String _teksKoordinat(LatLng titik) =>
    '${titik.latitude.toStringAsFixed(6)}, ${titik.longitude.toStringAsFixed(6)}';

/// Membuka layar pemilih titik di peta OpenStreetMap.
/// Mengembalikan koordinat yang dipilih, atau `null` jika dibatalkan.
Future<LatLng?> bukaPemilihTitik(BuildContext context, {LatLng? awal}) {
  return Navigator.of(context).push<LatLng>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => _HalamanPilihTitik(awal: awal),
    ),
  );
}

/// Komponen bersama "Pilih di peta" untuk Form Buat/Edit Event (layar 8) dan Form Ajukan Usulan (layar 11).
/// Berisi kolom teks lokasi dan tombol untuk menandai titik di peta. Setiap perubahan dikirim lewat
/// [onBerubah]; simpan `teks` ke kolom `lokasi_teks`, serta `lat` dan `lng` ke kolom koordinat.
///
/// Contoh:
/// ```dart
/// PilihDiPeta(
///   awal: LokasiTerpilih(teks: ev.lokasiTeks, lat: ev.lat, lng: ev.lng),
///   errorTeks: _errorLokasi,
///   onBerubah: (lokasi) => _lokasi = lokasi,
/// )
/// ```
class PilihDiPeta extends StatefulWidget {
  final LokasiTerpilih? awal;
  final ValueChanged<LokasiTerpilih> onBerubah;

  /// Pesan error untuk kolom teks lokasi, misalnya saat kosong.
  final String? errorTeks;

  final String label;
  final String hintTeks;
  final bool enabled;

  const PilihDiPeta({
    super.key,
    this.awal,
    required this.onBerubah,
    this.errorTeks,
    this.label = 'Lokasi',
    this.hintTeks = 'Alamat atau titik kumpul',
    this.enabled = true,
  });

  @override
  State<PilihDiPeta> createState() => _PilihDiPetaState();
}

class _PilihDiPetaState extends State<PilihDiPeta> {
  late final _teksController = TextEditingController(text: widget.awal?.teks ?? '');
  late LatLng? _titik = widget.awal?.adaKoordinat == true
      ? LatLng(widget.awal!.lat!, widget.awal!.lng!)
      : null;

  @override
  void dispose() {
    _teksController.dispose();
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
    final hasil = await bukaPemilihTitik(context, awal: _titik);
    if (hasil == null || !mounted) return;
    setState(() => _titik = hasil);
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
        Text(widget.label, style: AppTextStyles.labelLarge),
        const SizedBox(height: 6),
        TextField(
          controller: _teksController,
          enabled: widget.enabled,
          onChanged: (_) => _kabari(),
          textInputAction: TextInputAction.next,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: widget.hintTeks,
            errorText: widget.errorTeks,
            prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.forest),
          ),
        ),
        const SizedBox(height: 12),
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

/// Layar penuh untuk menandai titik: geser peta sampai penanda di tengah tepat di lokasi.
class _HalamanPilihTitik extends StatefulWidget {
  final LatLng? awal;

  const _HalamanPilihTitik({this.awal});

  @override
  State<_HalamanPilihTitik> createState() => _HalamanPilihTitikState();
}

class _HalamanPilihTitikState extends State<_HalamanPilihTitik> {
  static const double _minZoom = 5.0;
  static const double _maxZoom = 19.0;

  final _peta = MapController();
  late LatLng _pusat = widget.awal ?? _pusatBawaan;
  late double _zoom = widget.awal != null ? 16.0 : 12.0;

  @override
  void dispose() {
    _peta.dispose();
    super.dispose();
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
              onPositionChanged: (camera, _) => setState(() {
                _pusat = camera.center;
                _zoom = camera.zoom;
              }),
              // Mengetuk peta memindahkan titik ke tempat yang diketuk.
              onTap: (_, titik) => _peta.move(titik, _peta.camera.zoom),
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
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bone.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
              ),
              child: Text(
                'Geser peta sampai penanda tepat di lokasi kegiatan, atau ketuk lokasinya.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.ink),
              ),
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
                Text('TITIK TERPILIH', style: AppTextStyles.labelStamp.copyWith(color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(_teksKoordinat(_pusat), style: AppTextStyles.bodyMedium),
                const SizedBox(height: 12),
                TombolUtama(
                  label: 'Gunakan titik ini',
                  ikonAwal: Icons.check,
                  onPressed: () => Navigator.of(context).pop(_pusat),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
