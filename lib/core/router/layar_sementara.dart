import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

// TODO: Pengganti sementara untuk layar milik paket lain. Hapus rutenya begitu layar asli digabung ke main.
class LayarSementara extends StatelessWidget {
  final String judul;
  final String pemilik;

  const LayarSementara({
    super.key,
    required this.judul,
    required this.pemilik,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Layar ini dikerjakan di $pemilik.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ),
      ),
    );
  }
}
