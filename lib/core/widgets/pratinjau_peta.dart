import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Pratinjau lokasi event: peta kecil (OpenStreetMap, sesuai Rencana) dan tombol buka di Google Maps.
/// Jika koordinat kosong (boleh kosong menurut ERD), peta diganti keterangan dan tombol mencari [lokasi].
class PratinjauPeta extends StatelessWidget {
  final double? lat;
  final double? lng;

  /// Teks lokasi, dipakai untuk pencarian di Google Maps saat koordinat kosong.
  final String lokasi;

  final double tinggi;

  const PratinjauPeta({
    super.key,
    required this.lat,
    required this.lng,
    required this.lokasi,
    this.tinggi = 140,
  });

  bool get _adaKoordinat => lat != null && lng != null;

  Uri get _tautanGoogleMaps => Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': _adaKoordinat ? '$lat,$lng' : lokasi,
      });

  Future<void> _bukaGoogleMaps(BuildContext context) async {
    var berhasil = false;
    try {
      berhasil = await launchUrl(_tautanGoogleMaps, mode: LaunchMode.externalApplication);
    } catch (_) {
      berhasil = false;
    }
    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Maps tidak bisa dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_adaKoordinat)
          Container(
            height: tinggi,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.button - 1),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(lat!, lng!),
                  initialZoom: 15,
                  // Hanya pratinjau: peta tidak bisa digeser supaya tidak mengganggu gulir halaman.
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'org.pedulilingkungan.pedulilingkungan',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(lat!, lng!),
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
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.button),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_off_outlined, size: 18, color: AppColors.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Titik lokasi belum ditandai di peta.',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _bukaGoogleMaps(context),
          icon: const Icon(Icons.map_outlined, size: 20),
          label: Text(_adaKoordinat ? 'Buka di Google Maps' : 'Cari di Google Maps'),
        ),
      ],
    );
  }
}
