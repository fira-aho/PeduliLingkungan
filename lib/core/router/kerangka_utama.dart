import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/data/auth_controller.dart';
import '../../features/auth/models/peran_pengguna.dart';
import '../widgets/app_bottom_nav.dart';

/// Kerangka layar utama: isi tab aktif dan navigasi bawah sesuai peran.
class KerangkaUtama extends StatelessWidget {
  final StatefulNavigationShell shell;

  const KerangkaUtama({
    super.key,
    required this.shell,
  });

  @override
  Widget build(BuildContext context) {
    final peran =
        context.watch<AuthController>().profil?.peran ?? PeranPengguna.anggota;

    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNav(
        peran: peran,
        indeksAktif: shell.currentIndex,
        // Menekan tab yang sedang aktif kembali ke halaman awal tab tersebut.
        onPilih: (indeks) => shell.goBranch(
          indeks,
          initialLocation: indeks == shell.currentIndex,
        ),
      ),
    );
  }
}
