import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/router/app_router.dart';
import 'core/supabase/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_controller.dart';
import 'features/proposals/data/usulan_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConfig.supabasePublishableKey,
  );

  runApp(const PeduliLingkunganApp());
}

class PeduliLingkunganApp extends StatefulWidget {
  const PeduliLingkunganApp({super.key});

  @override
  State<PeduliLingkunganApp> createState() => _PeduliLingkunganAppState();
}

class _PeduliLingkunganAppState extends State<PeduliLingkunganApp> {
  // Dibuat sekali di sini (bukan di build) supaya router tidak dibuat ulang setiap layar digambar ulang.
  final _auth = AuthController();
  late final GoRouter _router = buatRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(create: (_) => UsulanController()),
      ],
      child: MaterialApp.router(
        title: 'Peduli Lingkungan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
