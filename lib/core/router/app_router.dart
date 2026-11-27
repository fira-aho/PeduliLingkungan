import '../../features/documentation/screens/upload_dokumentasi_screen.dart';
import '../../features/events/screens/realisasi_biaya_screen.dart';
import '../../features/notifications/screens/notifikasi_screen.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_controller.dart';
import '../../features/auth/screens/ganti_password_screen.dart';
import '../../features/auth/screens/kelola_pengguna_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/events/screens/beranda_screen.dart';
import '../../features/events/screens/buat_pengumuman_screen.dart';
import '../../features/events/screens/daftar_event_screen.dart';
import '../../features/events/screens/detail_event_screen.dart';
import '../../features/events/screens/form_event_screen.dart';
import '../../features/events/screens/persetujuan_dokumentasi_screen.dart';
import '../../features/profile/screens/profil_screen.dart';
import '../../features/proposals/screens/daftar_usulan_masuk_screen.dart';
import '../../features/proposals/screens/form_ajukan_usulan_screen.dart';
import '../../features/proposals/screens/usulan_saya_screen.dart';
import 'aturan_akses.dart';
import 'kerangka_utama.dart';

/// Waktu tampil minimal Splash setiap kali aplikasi dibuka.
const lamaSplashMinimal = Duration(milliseconds: 1500);

/// Membuat router aplikasi. Panggil sekali saja, lalu simpan hasilnya (jangan di dalam build).
/// Router memeriksa ulang akses setiap kali [auth] berubah (login, logout, profil termuat)
/// dan saat waktu tampil minimal Splash habis.
GoRouter buatRouter(AuthController auth) {
  // Router hidup selama aplikasi berjalan, jadi penanda dan timer ini tidak perlu dibersihkan.
  final splashSelesai = ValueNotifier<bool>(false);
  Timer(lamaSplashMinimal, () => splashSelesai.value = true);

  return GoRouter(
    initialLocation: Rute.splash,
    refreshListenable: Listenable.merge([auth, splashSelesai]),
    redirect: (context, state) => tentukanRedirect(
      lokasi: state.matchedLocation,
      splashSelesai: splashSelesai.value,
      sudahMasuk: auth.isLoggedIn,
      peran: auth.profil?.peran,
    ),
    routes: [
      GoRoute(
        path: Rute.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Rute.masuk,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Rute.daftar,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Layar penuh tanpa navigasi bawah. Ditaruh sebelum shell supaya /event/buat tidak terbaca sebagai /event/:id.
      GoRoute(
        path: Rute.buatEvent,
        builder: (context, state) => const FormEventScreen(),
      ),
      GoRoute(
        path: Rute.ajukanUsulan,
        builder: (context, state) => const FormAjukanUsulanScreen(),
      ),
      GoRoute(
        path: Rute.notifikasi,
        builder: (context, state) => const NotifikasiScreen(),
      ),
      // Layar 26: khusus Admin, dibuka dari kartu "Kelola Pengguna" di Profil Admin (F16).
      GoRoute(
        path: Rute.kelolaPengguna,
        builder: (context, state) => const KelolaPenggunaScreen(),
      ),
      // Layar 27: semua peran, dibuka dari baris "Ganti Password" di Profil.
      GoRoute(
        path: Rute.gantiPassword,
        builder: (context, state) => const GantiPasswordScreen(),
      ),

      // Empat tab utama. Urutan cabang sama dengan urutan tab di AppBottomNav.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => KerangkaUtama(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.beranda,
                builder: (context, state) => const BerandaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.event,
                builder: (context, state) => const DaftarEventScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => DetailEventScreen(
                      eventId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'dokumentasi',
                        builder: (context, state) => UploadDokumentasiScreen(
                          eventId: state.pathParameters['id']!,
                          judulEvent: state.extra as String?,
                        ),
                      ),
                      GoRoute(
                        path: 'realisasi',
                        builder: (context, state) => RealisasiBiayaScreen(
                          eventId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'persetujuan-dokumentasi',
                        builder: (context, state) => PersetujuanDokumentasiScreen(
                          eventId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'pengumuman',
                        builder: (context, state) => BuatPengumumanScreen(
                          eventId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.usulanSaya,
                builder: (context, state) => const UsulanSayaScreen(),
              ),
              GoRoute(
                path: Rute.usulanMasuk,
                builder: (context, state) => const DaftarUsulanMasukScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rute.profil,
                builder: (context, state) => const ProfilScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}


