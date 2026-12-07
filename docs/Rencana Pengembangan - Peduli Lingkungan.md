# Rencana Pengembangan: Peduli Lingkungan

Dokumen ini menjembatani PRD, ERD, dan desain Stitch menuju kode Flutter. Tidak ada pembagian peran tetap: semua anggota ikut menulis kode. Pembagian paket kerja bersifat **usulan** dan bisa diubah sesuai kesepakatan kelompok.

**Dokumen acuan:** PRD v1.1, ERD versi 5 (`ERD - Peduli Lingkungan.md`), daftar 30 UI (Tahap 1 = 20 layar), skrip SQL `supabase/01` s/d `07_laporan_tertulis_dokumentasi.sql`, desain Stitch.

---

## 1. Tech Stack

| Lapisan | Pilihan | Catatan |
| --- | --- | --- |
| Aplikasi | **Flutter (Dart)** | Keputusan tim |
| Database, autentikasi, foto | **Supabase** (PostgreSQL, Auth, Storage) | Keputusan tim |
| Peta | OpenStreetMap lewat `flutter_map` | Untuk "Pilih di peta". "Buka di peta" cukup membuka tautan eksternal |
| Kontrol versi | GitHub | Satu repo bersama |

**Paket Flutter yang disarankan** (pakai versi terbaru di pub.dev dan cek kompatibilitasnya sebelum dikunci):

| Kebutuhan | Paket |
| --- | --- |
| Koneksi Supabase | `supabase_flutter` |
| Navigasi | `go_router` |
| State management | `provider` (sederhana). Sesuaikan dengan yang diajarkan di mata kuliah, lalu **pilih satu dan pakai seragam** |
| Font | `google_fonts` (Newsreader dan Source Sans 3) |
| Ambil foto | `image_picker` |
| Pilih file PDF (proposal & laporan dokumentasi) | `file_picker` |
| Peta | `flutter_map`, `latlong2` |
| Geocoding alamat (Nominatim) | `http` |
| Buka tautan peta & berkas PDF | `url_launcher` |
| Format tanggal Indonesia | `intl` |

---

## 2. Token Desain (dari Stitch, arah Tanah & Daun)

Dipakai di `ThemeData` supaya semua layar seragam.

| Token | Nilai | Dipakai untuk |
| --- | --- | --- |
| bone | `#F6F1E7` | Latar layar |
| cardTint | `#EDE6D6` | Kartu dan panel |
| forest | `#1F4D3A` | Judul aksen, navigasi aktif, tag aktif |
| ink | `#1E2A24` | Teks utama |
| muted | `#5A645D` | Teks pendukung |
| border | `#8A8372` | Border input |
| terracotta | `#B04426` | **Satu** aksi utama per layar |
| brick | `#9E3B22` | Error dan status ditolak atau dibatalkan |
| introTint | `#E3EADF` | Panel pengantar di Form Usulan |

Radius: kartu 12, tombol dan input 8, tag status 4. Font judul **Newsreader** (sesuai tema Stitch), teks **Source Sans 3**.

---

## 3. Struktur Proyek Flutter

Dikelompokkan per fitur supaya tiap anggota bekerja di folder berbeda dan jarang bentrok di Git.

```text
lib/
  main.dart
  core/
    theme/            token warna, font, ThemeData
    router/           go_router, penjaga akses per peran (`aturan_akses.dart`)
    services/         layanan bersama: `geocoding_service.dart` (forward & reverse geocoding Nominatim)
    supabase/         inisialisasi klien & konfigurasi
    widgets/          komponen bersama: DateStamp, StatusTag, tombol utama, BottomNav, RencanaBiaya, InputAlamatOtomatis, PilihDiPeta, PratinjauPeta, PemilihPanitia, LoncengNotifikasi
  features/
    auth/             splash, login, register, kelola pengguna (khusus Admin), ganti password
    events/           beranda, daftar event, detail event, form buat/edit event, tugas panitia (layar 28, 29, 30)
    proposals/        form usulan, usulan saya, usulan masuk, detail usulan, formulir persetujuan
    documentation/    upload dokumentasi (foto before-after & laporan tertulis PDF)
    profile/          profil
    notifications/    pusat notifikasi (semua jenis, semua peran)
    (tiap fitur: models/, data/ (repository), screens/, widgets/)
docs/                 PRD, ERD, rencana ini, tangkapan layar desain
```

### Pemetaan Frame Desain Stitch ke Layar Aplikasi

Desain di Stitch berjumlah sekitar 38 frame setelah perubahan peran Admin (belum termasuk layar 27 sampai 30 dan varian barunya, yang kodenya ditetapkan di dokumen prompt desain) karena memuat varian peran dan kondisi. Di kode, varian itu menjadi **satu layar dengan beberapa kondisi**, bukan layar terpisah.

| Layar di kode | Frame desain | Catatan |
| --- | --- | --- |
| Splash, Login, Register | 1, 2, 3 | Tidak ada kolom kode pengurus. Frame F6 (kode salah) dihapus |
| Beranda | 4, F1 | Isi dan navigasi menyesuaikan peran. Tiap kartu event punya "Lihat detail" yang membuka ringkasan di tempat (peta mini OpenStreetMap dan tombol Buka di Google Maps). Lonceng untuk **semua peran** |
| Daftar Event | 5, F12, F9, F11a, F11b | Navigasi menyesuaikan peran. F9 kosong, F11a memuat, F11b error |
| Detail Event | 6, F15, F3, F2, F14, F5 | Kondisi: Anggota belum daftar (6), Anggota terdaftar Akan Datang (F15), Anggota terdaftar Berlangsung (F3), Pengurus Akan Datang (F2), Pengurus Berlangsung (F14). F5 adalah dialog batalkan. Menampilkan panitia, pengumuman, perbandingan rencana dan realisasi biaya, hasil dokumentasi disetujui (galeri foto & daftar Laporan Tertulis PDF yang dapat dibuka/diunduh), dan kartu **Tugas Saya** bagi pemegang jabatan. **Tidak ada frame khusus untuk status Selesai**: tampilannya sama dengan Berlangsung dengan tag Selesai |
| Form Event | 8, F7 | Satu form untuk buat dan edit. Memakai `InputAlamatOtomatis` & `PilihDiPeta` (autocomplete alamat saat mengetik dan reverse geocoding saat mengetuk peta), bagian **Panitia** dengan Pemilih Panitia, dan edit dapat mengganti panitia |
| Daftar Usulan Masuk | 9, F10a | F10a kosong |
| Detail Usulan | 10, F4 | F4 adalah sheet tolak |
| Formulir Persetujuan | 14, S1 | S1 adalah dialog sukses |
| Form Ajukan Usulan | 11, S2, S3 | S2 error unggah, S3 file terpilih. Lokasi memakai `InputAlamatOtomatis` & `PilihDiPeta` |
| Usulan Saya | 12, F10b | F10b kosong |
| Dokumentasi Event | 13, F8 | Satu layar untuk dua peran. Mendukung unggah foto before-after dan **Laporan Tertulis Kegiatan (PDF maks 5 MB)** beserta tombol "Lihat / Unduh PDF". Kolom estimasi sampah hanya untuk Pengurus. Seluruh item tampil beserta statusnya (Menunggu, Disetujui, Ditolak) |
| Notifikasi | 15, S4 | S4 kosong. **Semua peran**, semua jenis notifikasi |
| Profil | 7, F13, F16 | Tag peran dan navigasi menyesuaikan peran. F16 adalah versi Admin dengan kartu "Kelola Pengguna" |
| Kelola Pengguna | 26, F17 | Khusus Admin, dibuka dari Profil. F17 adalah dialog konfirmasi ubah peran |
| Ganti Password | 27 | Semua peran, dibuka dari Profil. Kode frame ditetapkan di dokumen prompt desain |
| Persetujuan Dokumentasi | 28 | Ketua event (cadangan Pengurus dan Admin), dibuka dari kartu Tugas Saya. Meninjau foto maupun laporan tertulis PDF (dengan kartu pratinjau PDF & tombol "Buka / Unduh PDF") |
| Realisasi Biaya | 29 | Bendahara event (cadangan), dibuka dari kartu Tugas Saya |
| Buat Pengumuman | 30 | Sekretaris event (cadangan), dibuka dari kartu Tugas Saya |

Navigasi bawah: Anggota memakai Beranda, Event, Usulan, Profil. Pengurus dan Admin memakai Beranda, Event, **Usulan Masuk**, Profil.

---

## 4. Pembagian Paket Kerja (Usulan)

Tidak ada peran tetap. Pekerjaan dibagi menjadi **lima paket** dengan beban yang diusahakan setara, dan setiap anggota memegang satu paket. Bobot dihitung kasar hanya untuk pemerataan: 1 = layar sederhana, 3 = layar dengan banyak logika. Pekerjaan non-layar (database, tema, komponen bersama, uji) ikut dihitung.

| Paket | Usulan pemegang | Isi | Layar | Bobot |
| --- | --- | --- | --- | --- |
| 1. Backend dan Autentikasi | Rafi | Proyek Supabase, skema, aturan akses, pemicu pendaftaran (4). Tabel notifikasi, fungsi setujui dan tolak usulan, bucket proposal (3). Peran Admin: migrasi, fungsi `ubah_peran` dan `daftar_pengguna`, catatan riwayat (1,5). **Tujuh poin pertama sudah selesai.** Menjalankan dan menguji migrasi 06 (panitia, tugas jabatan, notifikasi, pengingat) beserta penjadwal harian (1,5) | 2 Login, 3 Register, 26 Kelola Pengguna, 27 Ganti Password | 18 |
| 2. Fondasi dan Tampilan Utama | Mahsyuri | Proyek Flutter, tema Tanah & Daun, komponen bersama (3). Router dengan penjaga akses per peran (1). Komponen "Pilih di peta" (2). Panel Ringkasan Event dan peta mini di Beranda (3). Komponen Pemilih Panitia (2). Lonceng untuk semua peran (0,5) | 1 Splash, 4 Beranda, 7 Profil (dengan kartu Kelola Pengguna untuk Admin dan tautan Ganti Password) | 17 |
| 3. Event | Raffa | Pencarian dan daftar event, detail event, RSVP, buat, ubah, dan batalkan event, rencana biaya di layar event, titik masuk Dokumentasi di Detail Event. Bagian Panitia di Form Event, termasuk mengganti panitia (1,5). Panitia, pengumuman, perbandingan realisasi biaya, dan kartu Tugas Saya di Detail Event (3) | 5 Daftar Event, 6 Detail Event, 8 Form Buat/Edit Event | 16 |
| 4. Usulan | Andika | Alur usulan dari pengajuan, unggah proposal, sampai persetujuan lewat formulir (kini dengan panitia, 1) atau penolakan dengan alasan. Tugas Ketua: Persetujuan Dokumentasi (3). Tugas Sekretaris: Buat Pengumuman (2) | 9 Daftar Usulan Masuk, 10 Detail Usulan, 11 Form Ajukan Usulan, 14 Formulir Persetujuan, 28 Persetujuan Dokumentasi, 30 Buat Pengumuman | 18 |
| 5. Dokumentasi, Notifikasi, dan Pendukung | Kevin | Unggah foto sebelum dan sesudah (satu layar untuk dua peran) dengan status foto (1,5), estimasi sampah, komponen Rencana Biaya (1,5), Pusat Notifikasi untuk semua jenis dan semua peran (1), tugas Bendahara: Realisasi Biaya (2,5), rencana uji, dan dokumentasi proyek (PRD, change log, laporan) (3) | 12 Status Usulan Saya, 13 Upload Dokumentasi, 15 Pusat Notifikasi, 29 Realisasi Biaya | 16,5 |

Total sekitar 85 poin, rata-rata 17 per orang. Paket 1 dan 4 paling besar (18), tetapi 7 poin Paket 1 sudah selesai. Selisih lainnya wajar untuk perkiraan kasar. Karena pekerjaannya bertambah banyak setelah review dosen, urutkan berdasarkan prioritas di bagian 5 dan kerjakan fase terakhir hanya jika waktu memungkinkan. **Nama pemegang hanya usulan**, silakan tukar antar paket selama kelima paket tetap terbagi habis.

**Ketergantungan antar paket**

- **Paket 1 (Supabase) dan Paket 2 (tema, komponen bersama, router) harus selesai lebih dulu** (Fase 0). Paket lain boleh membuat kerangka layarnya sambil menunggu, lalu memasang tema begitu siap.
- **Komponen "Pilih di peta" (Paket 2)** dibutuhkan layar 8 (Paket 3) dan layar 11 (Paket 4). **Komponen Rencana Biaya (Paket 5)** dibutuhkan layar 8, 11, dan 14, dan ditampilkan di layar 6 dan 10. Sampai komponen itu selesai, kolom lokasi memakai teks saja (koordinat boleh kosong di ERD) dan kolom biaya memakai tiga kolom angka sederhana.
- **Fungsi setujui dan tolak usulan (Paket 1)** dibutuhkan layar 10 dan 14 (Paket 4). Sampai fungsi itu siap, Paket 4 mengerjakan tampilan dengan data contoh.
- **Router dan penjaga akses (Paket 2) mengenal tiga peran:** layar Pengurus terbuka untuk Pengurus dan Admin, sedangkan layar 26 hanya untuk Admin. Fungsi `ubah_peran` dan `daftar_pengguna` sudah tersedia di database.
- **Migrasi database 06 (Paket 1) harus dijalankan lebih dulu**, karena event kini dibuat lewat fungsi `buat_event` (bukan insert langsung) dan `setujui_usulan` berganti tanda tangan. Paket 3 dan 4 tidak boleh memanggil cara lama.
- **Komponen Pemilih Panitia (Paket 2)** dibutuhkan layar 8 (Paket 3) dan layar 14 (Paket 4). **Kartu Tugas Saya (Paket 3)** membuka layar 28 dan 30 (Paket 4) dan layar 29 (Paket 5). Sampai komponen dan layar itu ada, kartu hanya menampilkan tombol yang belum aktif.
- **Pusat Notifikasi (Paket 5)** bergantung pada tabel notifikasi dari Paket 1. Lencana lonceng di layar 4 (Paket 2) membaca tabel yang sama.
- **Repository:** tiap pemegang paket menulis repository untuk layarnya sendiri di `features/.../data`, mengikuti skema dari Paket 1. Paket 1 menyediakan repository autentikasi sebagai contoh.

**Uji silang tanpa peran khusus:** setiap paket diuji oleh pemegang paket berikutnya sebelum digabung ke cabang utama (Paket 1 diuji pemegang Paket 2, Paket 2 oleh Paket 3, dan seterusnya, Paket 5 diuji pemegang Paket 1). Penguji memakai kriteria "selesai jika" di bagian 5, dan mencoba alur sebagai **Anggota dan Pengurus**.

Jika dosen menanyakan pembagian kerja, jelaskan bahwa semua anggota menulis kode, dan tiap anggota bertanggung jawab atas paketnya.

---

## 5. Urutan Pengerjaan dan Kriteria Selesai

Kerjakan berurutan. Satu fase harus lolos uji sebelum fase berikutnya dimulai.

### Fase 0: Fondasi

- Repo GitHub, proyek Flutter, struktur folder, `.gitignore` (termasuk file kunci).
- Proyek Supabase, skema dari ERD, aturan akses, bucket `proposal` dan `dokumentasi`.
- `core/theme` dan komponen bersama (DateStamp, StatusTag, tombol utama).

**Selesai jika:** aplikasi kosong bisa dijalankan di semua laptop anggota, terhubung ke Supabase, dan memakai tema Tanah & Daun.

### Fase 1: Autentikasi dan Peran (FR-01, FR-02, FR-19, FR-20, FR-27, FR-28, FR-38)

Layar 1, 2, 3, tombol Keluar di 7, layar 26 (Kelola Pengguna) beserta dialog konfirmasi ubah peran, dan layar 27 (Ganti Password, FR-38; password lama diperiksa dulu sebelum diganti).

**Selesai jika:** pendaftar baru selalu menjadi Anggota (peran yang dikirim aplikasi diabaikan server), serta login dan logout berfungsi. Admin dapat melihat daftar pengguna beserta email, mencari, mempromosikan Anggota menjadi Pengurus, dan menurunkannya; Anggota dan Pengurus tidak bisa melakukannya. Admin tidak bisa mengubah perannya sendiri maupun Admin lain, dan setiap perubahan tercatat di riwayat peran. Anggota **tidak bisa** membuka layar Pengurus maupun layar Admin, termasuk lewat panggilan langsung ke database.

### Fase 2: Event dan Panitia (FR-03, FR-09, FR-10, FR-15, FR-23, FR-30, FR-31, FR-37)

Layar 4 (dengan "Lihat detail" dan peta mini), 5, 6, 8 (buat dan edit, termasuk bagian Panitia), dialog batalkan, komponen Rencana Biaya dan Pemilih Panitia.

**Selesai jika:** Pengurus dan Admin hanya bisa menerbitkan event jika ketiga jabatan terisi tiga orang berbeda (Anggota atau Pengurus), dan bisa mengganti panitia lewat Edit Event. Event dibuat lewat fungsi `buat_event`, bukan insert langsung. Detail Event menampilkan panitia, rencana biaya, dan sumber dana. "Lihat detail" di Beranda membuka ringkasan di tempat dengan peta mini, dan tombol Google Maps membuka lokasi yang sama. Status event tampil benar sesuai tanggal dan jam.

### Fase 3: Usulan (FR-04, FR-05, FR-06, FR-07, FR-22, FR-23, FR-24, FR-30)

Layar 9, 10, 11, 12, 14 (dengan bagian Panitia), dialog tolak, dan pemilih file PDF.

**Selesai jika:** Anggota bisa mengirim usulan lengkap dengan proposal PDF, rencana biaya, dan sumber dana. File yang bukan PDF atau lebih dari 5 MB ditolak. Pengurus bisa membuka proposal, menolak dengan alasan wajib, atau menyetujui lewat Formulir Persetujuan yang mewajibkan tiga jabatan panitia dan membuat event sesuai isinya. Anggota lain tidak bisa membuka proposal orang lain.

### Fase 4: RSVP dan Dokumentasi (FR-11, FR-13, FR-14)

Tombol daftar dan titik masuk Dokumentasi di layar 6, layar 13 (dengan status foto).

**Selesai jika:** Anggota bisa mendaftar dan tidak bisa mendaftar dua kali atau melebihi kuota. Peserta dan panitia bisa mengunggah foto sebelum dan sesudah, dan status foto (Menunggu, Disetujui, Ditolak) tampil di layar. Foto milik Ketua, Pengurus, dan Admin langsung Disetujui.

### Fase 5: Tugas Jabatan (FR-32, FR-33, FR-34)

Kartu Tugas Saya di layar 6, layar 28 (Persetujuan Dokumentasi), layar 29 (Realisasi Biaya), dan layar 30 (Buat Pengumuman).

**Selesai jika:** kartu Tugas Saya hanya tampil bagi pemegang jabatan di event itu (dan Pengurus serta Admin sebagai cadangan). Ketua dapat menyetujui foto atau menolaknya dengan alasan, dan foto yang ditolak dapat diganti pengunggahnya. Bendahara dapat mengisi realisasi biaya setelah event dimulai, dan Detail Event menampilkan rencana dibanding realisasi beserta selisihnya. Sekretaris dapat membuat pengumuman yang tampil di Detail Event. Anggota yang bukan pemegang jabatan **tidak bisa** melakukan ketiganya, termasuk lewat panggilan langsung ke database.

### Fase 6: Notifikasi dan Pengingat (FR-08, FR-12, FR-25, FR-35, FR-36)

Layar 15 untuk semua peran, dan lonceng dengan lencana di layar 4.

**Selesai jika:** semua jenis notifikasi di ERD muncul untuk penerima yang benar (usulan masuk ke Pengurus dan Admin, hasil usulan, penunjukan panitia, foto menunggu dan hasilnya, pengumuman, event dibatalkan atau diundur, pengingat). Lencana berkurang setelah dibuka, dan pengguna hanya melihat notifikasi miliknya. Pengingat H-2 dan H-1 muncul untuk peserta dan panitia event yang tidak dibatalkan, tanpa notifikasi ganda. Penjadwal harian aktif, atau perintah manual `select public.kirim_pengingat();` siap dipakai saat demo. Keterbatasan yang diterima: notifikasi hanya terlihat saat aplikasi dibuka, bukan push.

### Fase 7: Penyempurnaan

- State kosong, loading, dan error di semua layar baru dan layar daftar.
- Fitur Low yang tersisa: FR-16 (galeri dampak, hanya foto disetujui), FR-17 (profil), dan layar Lupa Password.

**Selesai jika:** semua FR High dan Medium lolos uji silang.

---

### Status Penyelesaian Aktual di Cabang `main`

Seluruh paket kerja (**Paket 1 sampai Paket 5**) dan fase wajib (**Fase 0 sampai Fase 6**, termasuk seluruh 20 layar Tahap 1 serta layar tugas panitia 26–30) telah selesai diimplementasikan dan digabungkan ke cabang `main`, termasuk penyelesaian revisi hasil demo dosen:

| Area / Fitur | Status | Keterangan Implementasi di `main` |
| --- | --- | --- |
| **Paket 1 — Backend, Migrasi & Auth** | Selesai | Migrasi `01` s/d `07` lengkap (termasuk `supabase/07_laporan_tertulis_dokumentasi.sql`), Login, Register, Kelola Pengguna (Layar 26), Ganti Password (Layar 27), serta RLS & RPC penuh |
| **Paket 2 — Fondasi, Profil, Navigasi & Peta** | Selesai | Tema *Tanah & Daun*, `AppRouter` + `AturanAkses`, Beranda (Layar 4 + panel ringkasan & peta mini), Profil (Layar 7), `PemilihPanitia`, serta layanan `GeocodingService` (`cariAlamat` forward geocoding & `reverseGeocode` dengan header aman `!kIsWeb`), `InputAlamatOtomatis` (debounce 500 ms), dan pembaruan `PilihDiPeta` |
| **Paket 3 — Event & Detail Event** | Selesai | Daftar Event (Layar 5), Form Event (Layar 8) terintegrasi `InputAlamatOtomatis` + `PilihDiPeta` + mode edit panitia, serta Detail Event (Layar 6) dengan kartu Tugas Saya, pengumuman, realisasi biaya, galeri foto & daftar **Laporan Tertulis (PDF)** disetujui |
| **Paket 4 — Usulan & Tugas Ketua/Sekretaris** | Selesai | Daftar Usulan Masuk (Layar 9), Detail Usulan (Layar 10), Form Ajukan Usulan (Layar 11) terintegrasi `InputAlamatOtomatis` + `PilihDiPeta` + `file_picker` PDF asli, Formulir Persetujuan (Layar 14, RPC 14 parameter), Persetujuan Dokumentasi (Layar 28 dengan pratinjau & unduh PDF untuk `jenis == 'laporan'`), dan Buat Pengumuman (Layar 30) |
| **Paket 5 — Dokumentasi, Notifikasi & Bendahara** | Selesai | Status Usulan Saya (Layar 12), Upload Dokumentasi (Layar 13) dengan foto before-after + **Laporan Tertulis Kegiatan (PDF maks 5 MB)** + tombol "Lihat / Unduh PDF", Pusat Notifikasi 13 jenis (Layar 15), `RencanaBiaya`, dan Realisasi Biaya (Layar 29) |
| **Verifikasi Kualitas (`analyze` & `test`)** | Selesai | `flutter analyze` bersih (0 error, 0 warning baru) dan seluruh suite `flutter test` (`+62: All tests passed!`, mencakup unit/widget test geocoding forward & reverse, `InputAlamatOtomatis`, `PilihDiPeta`, model & validasi dokumentasi PDF, router akses, ganti password, dan notifikasi) lulus |

---

## 6. Aturan Tim

1. **Kunci rahasia tidak boleh masuk Git.** Simpan URL dan kunci Supabase di file lokal yang masuk `.gitignore` (misalnya `env.json` dengan `--dart-define-from-file`, atau `flutter_dotenv`).
2. **Hanya kunci publik (anon) yang boleh ada di aplikasi.** Kunci `service_role` Supabase **tidak boleh pernah** dimasukkan ke kode aplikasi karena melewati semua aturan akses.
3. **Satu cabang per modul** (contoh: `feature/auth`, `feature/event`). Digabung ke cabang utama lewat pull request yang ditinjau minimal satu anggota lain.
4. **Satu tugas, satu layar, lalu dijalankan dan dicek** sebelum lanjut, sama seperti saat membuat desain di Stitch.
5. **Setiap perubahan yang memengaruhi PRD atau ERD dicatat** di change log.
6. **Kode hasil AI tetap harus dipahami** oleh anggota yang memegang modul itu, karena bisa ditanyakan dosen.

---

## 7. Memakai AI Agen (Antigravity) dengan Terarah

Supaya agen tidak "tersesat", beri arahan tertulis di setiap tugas, dan jangan menyuruh membuat seluruh aplikasi sekaligus.

**Awal sesi:** minta agen membaca `docs/` (PRD, ERD, rencana ini) lebih dulu.

**Template prompt per tugas** (ganti bagian dalam kurung):

```text
Baca docs/prd-peduli-lingkungan.md, docs/erd-peduli-lingkungan.md, dan docs/rencana-pengembangan-peduli-lingkungan.md terlebih dahulu.

Tugas: kerjakan HANYA [nama layar atau modul] sesuai desain Stitch proyek '[nama proyek Stitch]'.
Aturan:
- Flutter dengan Dart. Gunakan token warna, font, dan radius dari core/theme. Jangan membuat gaya baru.
- Dari Stitch ambil HANYA tata letak dan teks layar. Jangan mengambil warna, tinggi tombol, atau tebal border dari tema Stitch (designMd), karena berbeda dengan core/theme (misalnya tombol utama di Stitch tertulis hijau, padahal di layar yang disetujui dan di core/theme berwarna terakota).
- Gunakan komponen bersama di core/widgets bila sudah ada.
- Data diambil lewat repository di features/[fitur]/data, bukan langsung dari widget.
- Teks UI dalam bahasa Indonesia. Jangan menambah fitur, label, atau teks yang tidak ada di PRD.
- Jangan mengubah file di luar features/[fitur] kecuali diminta.
- Setelah selesai, jalankan aplikasi dan jelaskan apa yang berubah serta cara mengujinya.
```

**Catatan tentang Stitch:** desain dari Stitch berbasis web (HTML). Agen akan menerjemahkannya ke widget Flutter, jadi hasilnya diperlakukan sebagai titik awal yang harus dibandingkan dengan tangkapan layar desain, bukan kode jadi.