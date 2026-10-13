import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/supabase/app_config.dart';
import 'core/supabase/supabase_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_controller.dart';
import 'features/auth/screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConfig.supabasePublishableKey,
  );

  runApp(const PeduliLingkunganApp());
}

class PeduliLingkunganApp extends StatelessWidget {
  const PeduliLingkunganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(),
      child: MaterialApp(
        title: 'Peduli Lingkungan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}

// TODO: Halaman ThemePreviewPage ini hanya untuk pratinjau tema sementara (Fase 0) dan akan dihapus saat pengembangan layar utama dimulai.
class ThemePreviewPage extends StatefulWidget {
  const ThemePreviewPage({super.key});

  @override
  State<ThemePreviewPage> createState() => _ThemePreviewPageState();
}

class _ThemePreviewPageState extends State<ThemePreviewPage> {
  String? _connectionStatus;
  bool _isLoading = false;

  // TODO: Metode dan tombol 'Tes koneksi Supabase' ini hanya untuk pengujian sementara dan akan dihapus.
  Future<void> _testSupabaseConnection() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = null;
    });

    try {
      await supabase.rpc('cek_kode_pengurus', params: {'p_kode': 'tes'});
      if (!mounted) return;
      setState(() {
        _connectionStatus = 'Terhubung ke Supabase';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connectionStatus = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peduli Lingkungan'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Peduli Lingkungan',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Aplikasi komunitas aksi bersih-bersih lingkungan untuk mewujudkan lingkungan yang bersih, sehat, dan lestari melalui aksi gotong royong.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  hintText: 'Masukkan nama Anda...',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {},
                child: const Text('Aksi Utama'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Aksi Sekunder'),
              ),
              const SizedBox(height: 16),
              // TODO: Tombol 'Tes koneksi Supabase' ini hanya untuk pengujian sementara dan akan dihapus.
              OutlinedButton(
                onPressed: _isLoading ? null : _testSupabaseConnection,
                child: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Tes koneksi Supabase'),
              ),
              if (_connectionStatus != null) ...[
                const SizedBox(height: 12),
                Text(
                  _connectionStatus!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _connectionStatus == 'Terhubung ke Supabase'
                        ? Colors.green
                        : Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

