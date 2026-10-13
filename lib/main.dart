import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const PeduliLingkunganApp());
}

class PeduliLingkunganApp extends StatelessWidget {
  const PeduliLingkunganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peduli Lingkungan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const ThemePreviewPage(),
    );
  }
}

// TODO: Halaman ThemePreviewPage ini hanya untuk pratinjau tema sementara (Fase 0) dan akan dihapus saat pengembangan layar utama dimulai.
class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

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
            ],
          ),
        ),
      ),
    );
  }
}
