import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pedulilingkungan/core/theme/app_theme.dart';
import 'package:pedulilingkungan/features/auth/data/auth_controller.dart';
import 'package:pedulilingkungan/features/auth/models/profil.dart';
import 'package:pedulilingkungan/features/notifications/data/notifikasi_repository.dart';
import 'package:pedulilingkungan/features/notifications/models/notifikasi_model.dart';
import 'package:pedulilingkungan/features/notifications/screens/notifikasi_screen.dart';
import 'package:pedulilingkungan/features/proposals/data/usulan_controller.dart';
import 'package:pedulilingkungan/features/proposals/models/status_usulan.dart';
import 'package:pedulilingkungan/features/proposals/models/usulan_event.dart';
import 'package:pedulilingkungan/features/proposals/screens/detail_usulan_screen.dart';
import 'package:provider/provider.dart';

class FakeNotifikasiRepository implements NotifikasiRepository {
  final List<NotifikasiModel> daftar;
  final List<String> ditandaiDibacaIds = [];

  FakeNotifikasiRepository(this.daftar);

  @override
  Future<List<NotifikasiModel>> ambilDaftarNotifikasi() async => daftar;

  @override
  Future<int> hitungBelumDibaca() async => daftar.where((n) => !n.dibaca).length;

  @override
  Future<void> tandaiDibaca(String notifikasiId) async {
    ditandaiDibacaIds.add(notifikasiId);
  }

  @override
  Future<void> tandaiSemuaDibaca() async {}
}

class FakeAuthController extends ChangeNotifier implements AuthController {
  @override
  Profil? get profil => const Profil(
        id: 'user-1',
        namaLengkap: 'Budi Santoso',
        peran: PeranPengguna.anggota,
      );

  @override
  bool get isPengurus => false;

  @override
  bool get isAdmin => false;

  @override
  bool get isPengelola => false;

  @override
  bool get isAnggota => true;

  @override
  bool get isLoading => false;

  @override
  bool get isLoggedIn => true;

  @override
  String? get errorMessage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeUsulanController extends ChangeNotifier implements UsulanController {
  String? lastLoadedUsulanId;
  UsulanEvent? detail;

  FakeUsulanController({this.detail});

  @override
  UsulanEvent? get selectedUsulan => detail;

  @override
  bool get isLoading => false;

  @override
  String? get errorMessage => null;

  @override
  Future<void> muatDetailUsulan(String id) async {
    lastLoadedUsulanId = id;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget buildTestApp({
    required NotifikasiRepository repo,
    required FakeUsulanController usulanController,
    List<String>? navigatedPaths,
  }) {
    final router = GoRouter(
      initialLocation: '/notifikasi',
      routes: [
        GoRoute(
          path: '/notifikasi',
          builder: (context, state) => NotifikasiScreen(repository: repo),
        ),
        GoRoute(
          path: '/event/:id',
          builder: (context, state) {
            navigatedPaths?.add('/event/${state.pathParameters['id']}');
            return Scaffold(
              body: Text('Event Detail: ${state.pathParameters['id']}'),
            );
          },
        ),
      ],
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: FakeAuthController()),
        ChangeNotifierProvider<UsulanController>.value(value: usulanController),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
  }

  UsulanEvent buatUsulanDummy(String id, StatusUsulan status) {
    return UsulanEvent(
      id: id,
      pengajuId: 'user-1',
      judul: 'Bersih Sungai Ciliwung',
      lokasiTeks: 'Jakarta Selatan',
      tanggalDiusulkan: DateTime(2026, 12, 1),
      alasan: 'Sampah menumpuk di pinggir sungai.',
      proposalPath: 'user-1/proposal.pdf',
      proposalNamaFile: 'proposal.pdf',
      status: status,
      dibuatPada: DateTime(2026, 11, 20),
    );
  }

  group('NotifikasiScreen _bukaNotifikasi Navigation Tests', () {
    for (final testCase in [
      (jenis: JenisNotifikasi.usulanBaru, label: 'usulan_masuk', status: StatusUsulan.menunggu),
      (jenis: JenisNotifikasi.usulanDisetujui, label: 'usulan_disetujui', status: StatusUsulan.disetujui),
      (jenis: JenisNotifikasi.usulanDitolak, label: 'usulan_ditolak', status: StatusUsulan.ditolak),
    ]) {
      testWidgets('menavigasi ke DetailUsulanScreen saat notifikasi ${testCase.label} diklik',
          (tester) async {
        const targetUsulanId = 'usulan-123';
        final repo = FakeNotifikasiRepository([
          NotifikasiModel(
            id: 'n-${testCase.label}',
            userId: 'user-1',
            jenis: testCase.jenis,
            judul: 'Notifikasi ${testCase.label}',
            isi: 'Ketuk untuk melihat detail usulan.',
            usulanId: targetUsulanId,
            eventId: testCase.jenis == JenisNotifikasi.usulanDisetujui ? 'event-99' : null,
            dibaca: false,
            dibuatPada: DateTime.now(),
          ),
        ]);
        final usulanCtrl = FakeUsulanController(
          detail: buatUsulanDummy(targetUsulanId, testCase.status),
        );

        await tester.pumpWidget(
          buildTestApp(repo: repo, usulanController: usulanCtrl),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Notifikasi ${testCase.label}'));
        await tester.pumpAndSettle();

        expect(repo.ditandaiDibacaIds, contains('n-${testCase.label}'));
        expect(find.byType(DetailUsulanScreen), findsOneWidget);
        expect(usulanCtrl.lastLoadedUsulanId, equals(targetUsulanId));
      });
    }

    testWidgets('tetap menavigasi ke Detail Event saat notifikasi hanya memiliki eventId',
        (tester) async {
      final visited = <String>[];
      final repo = FakeNotifikasiRepository([
        NotifikasiModel(
          id: 'n-panitia',
          userId: 'user-1',
          jenis: JenisNotifikasi.panitiaDitunjuk,
          judul: 'Kamu ditunjuk sebagai panitia',
          isi: 'Kamu ditunjuk sebagai Bendahara.',
          usulanId: null,
          eventId: 'event-77',
          dibaca: true,
          dibuatPada: DateTime.now(),
        ),
      ]);
      final usulanCtrl = FakeUsulanController();

      await tester.pumpWidget(
        buildTestApp(
          repo: repo,
          usulanController: usulanCtrl,
          navigatedPaths: visited,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kamu ditunjuk sebagai panitia'));
      await tester.pumpAndSettle();

      expect(visited, equals(['/event/event-77']));
      expect(find.text('Event Detail: event-77'), findsOneWidget);
    });
  });
}
