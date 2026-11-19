import 'package:flutter/material.dart';
import '../../features/auth/models/peran_pengguna.dart';
import '../supabase/supabase_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Jabatan panitia yang melekat pada satu event (bukan peran akun).
enum JabatanPanitia {
  ketua('Ketua'),
  sekretaris('Sekretaris'),
  bendahara('Bendahara');

  final String label;

  const JabatanPanitia(this.label);

  /// Nilai kolom `jabatan` di tabel `panitia_event`.
  String get kode => name;
}

/// Calon panitia: hanya Anggota dan Pengurus. Admin tidak boleh ditunjuk menjadi panitia.
class CalonPanitia {
  final String id;
  final String namaLengkap;
  final PeranPengguna peran;

  const CalonPanitia({
    required this.id,
    required this.namaLengkap,
    required this.peran,
  });

  String get inisial => namaLengkap
      .trim()
      .split(RegExp(r'\s+'))
      .where((k) => k.isNotEmpty)
      .take(2)
      .map((k) => k[0].toUpperCase())
      .join();
}

/// Memuat calon panitia dari tabel `profiles` dengan peran Anggota atau Pengurus, urut nama.
/// Email tidak diambil: Pemilih Panitia hanya menampilkan nama dan peran.
Future<List<CalonPanitia>> muatCalonPanitiaDariSupabase() async {
  final data = await supabase
      .from('profiles')
      .select('id, nama_lengkap, role')
      .inFilter('role', ['anggota', 'pengurus'])
      .order('nama_lengkap', ascending: true);

  return data
      .map((baris) => CalonPanitia(
            id: baris['id'] as String,
            namaLengkap: (baris['nama_lengkap'] as String?) ?? '',
            peran: PeranPengguna.fromString(baris['role'] as String?),
          ))
      // Lapis pengaman kedua: Admin tidak pernah tampil walau data berubah.
      .where((c) => c.peran != PeranPengguna.admin)
      .toList();
}

/// Membuka Pemilih Panitia (F19) sebagai lembar bawah untuk satu [jabatan].
/// Mengembalikan calon yang dipilih, atau `null` jika lembar ditutup tanpa memilih.
///
/// [terpilihId] adalah pemegang jabatan ini saat ini (ditandai centang).
/// [jabatanLain] berisi id pengguna yang sudah memegang jabatan lain di event yang sama;
/// mereka ditampilkan nonaktif karena satu orang hanya boleh memegang satu jabatan.
/// [muatCalon] bisa diganti untuk pengujian; bawaannya [muatCalonPanitiaDariSupabase].
///
/// Contoh (di form event):
/// ```dart
/// final ketua = await tampilkanPemilihPanitia(
///   context,
///   jabatan: JabatanPanitia.ketua,
///   terpilihId: _ketuaId,
///   jabatanLain: {
///     if (_sekretarisId != null) _sekretarisId!: JabatanPanitia.sekretaris,
///     if (_bendaharaId != null) _bendaharaId!: JabatanPanitia.bendahara,
///   },
/// );
/// ```
Future<CalonPanitia?> tampilkanPemilihPanitia(
  BuildContext context, {
  required JabatanPanitia jabatan,
  String? terpilihId,
  Map<String, JabatanPanitia> jabatanLain = const {},
  Future<List<CalonPanitia>> Function()? muatCalon,
}) {
  return showModalBottomSheet<CalonPanitia>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bone,
    barrierColor: AppColors.ink.withValues(alpha: 0.4),
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      side: BorderSide(color: AppColors.border.withValues(alpha: 0.6)),
    ),
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.75,
      child: _LembarPemilihPanitia(
        jabatan: jabatan,
        terpilihId: terpilihId,
        jabatanLain: jabatanLain,
        muatCalon: muatCalon ?? muatCalonPanitiaDariSupabase,
      ),
    ),
  );
}

class _LembarPemilihPanitia extends StatefulWidget {
  final JabatanPanitia jabatan;
  final String? terpilihId;
  final Map<String, JabatanPanitia> jabatanLain;
  final Future<List<CalonPanitia>> Function() muatCalon;

  const _LembarPemilihPanitia({
    required this.jabatan,
    required this.terpilihId,
    required this.jabatanLain,
    required this.muatCalon,
  });

  @override
  State<_LembarPemilihPanitia> createState() => _LembarPemilihPanitiaState();
}

class _LembarPemilihPanitiaState extends State<_LembarPemilihPanitia> {
  late Future<List<CalonPanitia>> _calon = widget.muatCalon();
  String _kataCari = '';

  void _muatUlang() => setState(() => _calon = widget.muatCalon());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Pilih ${widget.jabatan.label}',
                  style: AppTextStyles.headlineSmall.copyWith(color: AppColors.ink),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Tutup',
                color: AppColors.ink,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pilih anggota atau pengurus. Satu orang hanya memegang satu jabatan.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (nilai) => setState(() => _kataCari = nilai.trim().toLowerCase()),
                textInputAction: TextInputAction.search,
                style: AppTextStyles.bodyMedium,
                decoration: const InputDecoration(
                  hintText: 'Cari nama anggota atau pengurus...',
                  prefixIcon: Icon(Icons.search, color: AppColors.border),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<CalonPanitia>>(
            future: _calon,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator(color: AppColors.forest));
              }
              if (snapshot.hasError) {
                return _PesanKosong(
                  teks: 'Daftar anggota gagal dimuat. Periksa koneksi internetmu, lalu coba lagi.',
                  onCobaLagi: _muatUlang,
                );
              }
              final daftar = snapshot.data!
                  .where((c) => c.namaLengkap.toLowerCase().contains(_kataCari))
                  .toList();
              if (daftar.isEmpty) {
                return _PesanKosong(
                  teks: _kataCari.isEmpty
                      ? 'Belum ada anggota atau pengurus.'
                      : 'Tidak ada nama yang cocok.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                itemCount: daftar.length,
                separatorBuilder: (context, i) => Divider(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.25),
                ),
                itemBuilder: (context, i) {
                  final calon = daftar[i];
                  return _BarisCalon(
                    calon: calon,
                    terpilih: calon.id == widget.terpilihId,
                    jabatanLain: widget.jabatanLain[calon.id],
                    onTap: () => Navigator.of(context).pop(calon),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BarisCalon extends StatelessWidget {
  final CalonPanitia calon;
  final bool terpilih;

  /// Jabatan lain yang sudah dipegang orang ini di event yang sama. Jika ada, baris dinonaktifkan.
  final JabatanPanitia? jabatanLain;

  final VoidCallback onTap;

  const _BarisCalon({
    required this.calon,
    required this.terpilih,
    required this.jabatanLain,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nonaktif = jabatanLain != null;

    final baris = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: terpilih ? AppColors.forest.withValues(alpha: 0.12) : null,
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: nonaktif ? AppColors.border : AppColors.forest,
              borderRadius: BorderRadius.circular(AppRadius.statusTag),
            ),
            child: Text(
              calon.inisial,
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.bone),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: nonaktif
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(calon.namaLengkap, style: AppTextStyles.bodyMedium),
                      Text(
                        'Sudah menjabat ${jabatanLain!.label}',
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 14),
                      ),
                    ],
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        calon.namaLengkap,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: terpilih ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      _TagPeran(peran: calon.peran),
                    ],
                  ),
          ),
          if (terpilih)
            const Icon(Icons.check, size: 20, color: AppColors.forest)
          else if (nonaktif)
            const Icon(Icons.not_interested, size: 20, color: AppColors.muted),
        ],
      ),
    );

    if (nonaktif) {
      return Semantics(
        enabled: false,
        child: Opacity(opacity: 0.5, child: baris),
      );
    }
    return Semantics(
      selected: terpilih,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
        child: baris,
      ),
    );
  }
}

/// Tag peran kecil tanpa email: Pengurus terisi, Anggota bergaris.
class _TagPeran extends StatelessWidget {
  final PeranPengguna peran;

  const _TagPeran({required this.peran});

  @override
  Widget build(BuildContext context) {
    final pengurus = peran == PeranPengguna.pengurus;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: pengurus ? AppColors.forest.withValues(alpha: 0.15) : null,
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
        border: pengurus ? null : Border.all(color: AppColors.border),
      ),
      child: Text(
        pengurus ? 'Pengurus' : 'Anggota',
        style: AppTextStyles.labelStamp.copyWith(
          color: pengurus ? AppColors.forest : AppColors.muted,
          letterSpacing: 0.2,
          height: 1.3,
        ),
      ),
    );
  }
}

class _PesanKosong extends StatelessWidget {
  final String teks;
  final VoidCallback? onCobaLagi;

  const _PesanKosong({
    required this.teks,
    this.onCobaLagi,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(teks, textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
          if (onCobaLagi != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onCobaLagi, child: const Text('Coba Lagi')),
          ],
        ],
      ),
    );
  }
}
