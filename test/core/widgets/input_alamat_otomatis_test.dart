import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/core/services/geocoding_service.dart';
import 'package:pedulilingkungan/core/theme/app_theme.dart';
import 'package:pedulilingkungan/core/widgets/input_alamat_otomatis.dart';
import 'package:pedulilingkungan/core/widgets/pilih_di_peta.dart';

void main() {
  group('InputAlamatOtomatis Widget Tests', () {
    testWidgets('debounce 500ms, minimal 3 karakter, pilih saran mengisi controller dan koordinat',
        (tester) async {
      final controller = TextEditingController();
      final queries = <String>[];
      String? selectedAlamat;
      double? selectedLat;
      double? selectedLng;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: InputAlamatOtomatis(
                controller: controller,
                label: 'Lokasi *',
                onCariAlamat: (q) async {
                  queries.add(q);
                  return const [
                    SaranAlamat(
                      alamat: 'Taman Menteng, Menteng, Jakarta Pusat',
                      lat: -6.196452,
                      lng: 106.829346,
                    ),
                    SaranAlamat(
                      alamat: 'Taman Suropati, Menteng, Jakarta Pusat',
                      lat: -6.199400,
                      lng: 106.832600,
                    ),
                  ];
                },
                onAlamatDipilih: (alamat, lat, lng) {
                  selectedAlamat = alamat;
                  selectedLat = lat;
                  selectedLng = lng;
                },
              ),
            ),
          ),
        ),
      );

      // Kurang dari 3 karakter tidak memicu pencarian
      await tester.enterText(find.byType(TextFormField), 'Ta');
      await tester.pump(const Duration(milliseconds: 600));
      expect(queries, isEmpty);

      // Ketik >= 3 karakter, belum mencari sebelum 500ms
      await tester.enterText(find.byType(TextFormField), 'Taman');
      await tester.pump(const Duration(milliseconds: 400));
      expect(queries, isEmpty);

      // Setelah 500ms, pencarian dipanggil sekali dan daftar saran tampil
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(queries, equals(['Taman']));
      expect(find.text('Taman Menteng, Menteng, Jakarta Pusat'), findsOneWidget);
      expect(find.text('Taman Suropati, Menteng, Jakarta Pusat'), findsOneWidget);

      // Ketuk salah satu saran
      await tester.tap(find.text('Taman Menteng, Menteng, Jakarta Pusat'));
      await tester.pumpAndSettle();

      // Controller terisi, callback dipanggil, daftar saran tertutup, tidak mencari ulang
      expect(controller.text, equals('Taman Menteng, Menteng, Jakarta Pusat'));
      expect(selectedAlamat, equals('Taman Menteng, Menteng, Jakarta Pusat'));
      expect(selectedLat, closeTo(-6.196452, 1e-6));
      expect(selectedLng, closeTo(106.829346, 1e-6));
      expect(find.text('Taman Suropati, Menteng, Jakarta Pusat'), findsNothing);
      expect(queries.length, equals(1));

      controller.dispose();
    });

    testWidgets('perubahan terprogram controller tidak memicu pencarian dan tombol clear bekerja',
        (tester) async {
      final controller = TextEditingController();
      int searchCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: InputAlamatOtomatis(
                controller: controller,
                onCariAlamat: (q) async {
                  searchCalls++;
                  return const [];
                },
              ),
            ),
          ),
        ),
      );

      // Simulasi pembaruan controller dari hasil tap peta (terprogram)
      controller.value = const TextEditingValue(
        text: 'Jl. Merdeka Barat, Jakarta Pusat',
      );
      await tester.pump(const Duration(milliseconds: 600));

      expect(searchCalls, equals(0));
      expect(find.byIcon(Icons.close), findsOneWidget);

      // Klik tombol hapus
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(controller.text, isEmpty);

      controller.dispose();
    });

    testWidgets('integrasi InputAlamatOtomatis dengan PilihDiPeta langsung memperbarui koordinat aktif',
        (tester) async {
      final controller = TextEditingController();
      LokasiTerpilih lokasi = const LokasiTerpilih(teks: '');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InputAlamatOtomatis(
                        controller: controller,
                        onCariAlamat: (_) async => const [
                          SaranAlamat(
                            alamat: 'Alun-Alun Bandung, Kota Bandung',
                            lat: -6.921857,
                            lng: 107.607089,
                          ),
                        ],
                        onAlamatDipilih: (alamat, lat, lng) {
                          setState(() {
                            lokasi = LokasiTerpilih(
                              teks: alamat,
                              lat: lat,
                              lng: lng,
                            );
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      PilihDiPeta(
                        awal: lokasi,
                        controller: controller,
                        tampilkanInputTeks: false,
                        onBerubah: (val) => setState(() => lokasi = val),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Pilih di peta'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Alun');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      await tester.tap(find.text('Alun-Alun Bandung, Kota Bandung'));
      await tester.pump();

      expect(find.text('Titik: -6.921857, 107.607089'), findsOneWidget);
      expect(find.text('Ubah'), findsOneWidget);
      expect(lokasi.lat, closeTo(-6.921857, 1e-6));
      expect(lokasi.lng, closeTo(107.607089, 1e-6));

      controller.dispose();
    });
  });
}
