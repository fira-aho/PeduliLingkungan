import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/router/app_router.dart';
import '../core/supabase/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_controller.dart';
import '../features/events/screens/daftar_event_screen.dart';
import '../features/events/screens/form_event_screen.dart';

/// Berkas uji pribadi: Raffa Nugraha (Paket 3 - Event)
///
/// Berkas ini berada di folder `lib/dev/` yang telah diabaikan oleh `.gitignore`.
/// Gunakan berkas ini untuk menjalankan dan menguji fitur Event secara terisolasi.
///
/// Cara menjalankan:
/// flutter run -d chrome -t lib/dev/main_dev_raffa.dart --web-port=5000 --dart-define-from-file=env.json
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConfig.supabasePublishableKey,
  );

  runApp(const DevRaffaApp());
}

class DevRaffaApp extends StatefulWidget {
  const DevRaffaApp({super.key});

  @override
  State<DevRaffaApp> createState() => _DevRaffaAppState();
}

class _DevRaffaAppState extends State<DevRaffaApp> {
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _authController,
      child: MaterialApp(
        title: 'Dev Event - Raffa',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // Opsi 1: Buka launcher dev cepat untuk memilih layar Event
        home: const DevEventLauncherScreen(),
        // Opsi 2 (Jika ingin uji routing penuh): buka dengan router aplikasi
        // Silakan ubah MaterialApp biasa ke MaterialApp.router jika ingin uji flow penuh
      ),
    );
  }
}

/// Launcher cepat untuk memilih dan menguji layar yang dikerjakan oleh Raffa
class DevEventLauncherScreen extends StatelessWidget {
  const DevEventLauncherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dev Paket 3: Event (Raffa)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status Pengguna Saat Ini:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    auth.isLoggedIn
                        ? 'Masuk sebagai: ${auth.profil?.namaLengkap ?? "Pengguna"} (${auth.profil?.peran.name ?? "anggota"})'
                        : 'Belum masuk (Bisa login dulu lewat aplikasi utama atau uji langsung)',
                    style: TextStyle(
                      color: auth.isLoggedIn ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Layar Paket 3 (Event):',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.list_alt),
            label: const Text('Buka Screen 5: Daftar Event (Cari & Filter)'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DaftarEventScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Buka Screen 8: Form Buat Event Baru'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FormEventScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.app_registration),
            label: const Text('Uji Alur Penuh (Buka Router Aplikasi)'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => MaterialApp.router(
                    title: 'Peduli Lingkungan',
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.lightTheme,
                    routerConfig: buatRouter(auth),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
