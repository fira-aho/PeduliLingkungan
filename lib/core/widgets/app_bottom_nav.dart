import 'package:flutter/material.dart';
import '../../features/auth/models/peran_pengguna.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Navigasi bawah aplikasi. Isi tab ketiga menyesuaikan peran:
/// Anggota melihat "Usulan" (Usulan Saya), Pengurus dan Admin melihat "Usulan Masuk".
///
/// Urutan indeks tetap untuk kedua peran: 0 Beranda, 1 Event, 2 Usulan / Usulan Masuk, 3 Profil.
/// Indeks dibuat sama supaya mudah dipasangkan dengan cabang router.
class AppBottomNav extends StatelessWidget {
  final PeranPengguna peran;
  final int indeksAktif;
  final ValueChanged<int> onPilih;

  const AppBottomNav({
    super.key,
    required this.peran,
    required this.indeksAktif,
    required this.onPilih,
  });

  List<_ItemNav> get _daftarItem => [
        const _ItemNav('Beranda', Icons.nature_people_outlined, Icons.nature_people),
        const _ItemNav('Event', Icons.event_outlined, Icons.event),
        peran == PeranPengguna.pengurus || peran == PeranPengguna.admin
            ? const _ItemNav('Usulan Masuk', Icons.inbox_outlined, Icons.inbox)
            : const _ItemNav('Usulan', Icons.add_task, Icons.add_task),
        const _ItemNav('Profil', Icons.person_outline, Icons.person),
      ];

  @override
  Widget build(BuildContext context) {
    final daftarItem = _daftarItem;

    // Material (bukan DecoratedBox) supaya efek sentuh InkWell tetap terlihat di atas latar.
    return Material(
      color: AppColors.bone,
      shape: Border(
        top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < daftarItem.length; i++)
                  Expanded(
                    child: _TombolNav(
                      item: daftarItem[i],
                      aktif: i == indeksAktif,
                      onTap: () => onPilih(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemNav {
  final String label;
  final IconData ikon;
  final IconData ikonAktif;

  const _ItemNav(this.label, this.ikon, this.ikonAktif);
}

class _TombolNav extends StatelessWidget {
  final _ItemNav item;
  final bool aktif;
  final VoidCallback onTap;

  const _TombolNav({
    required this.item,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? AppColors.forest : AppColors.muted;

    return Semantics(
      selected: aktif,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            // Penanda tab aktif: garis 32 x 3 di tepi atas.
            if (aktif)
              Align(
                alignment: Alignment.topCenter,
                child: Container(width: 32, height: 3, color: AppColors.forest),
              ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(aktif ? item.ikonAktif : item.ikon, size: 24, color: warna),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label.toUpperCase(),
                      maxLines: 1,
                      style: AppTextStyles.labelStamp.copyWith(
                        color: warna,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
