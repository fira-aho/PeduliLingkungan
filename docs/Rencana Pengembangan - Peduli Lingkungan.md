# Rencana Pengembangan: Peduli Lingkungan

Dokumen ini menjembatani PRD, ERD, dan desain Stitch menuju kode Flutter. Tidak ada pembagian peran tetap: semua anggota ikut menulis kode. Pembagian paket kerja bersifat **usulan** dan bisa diubah sesuai kesepakatan kelompok.

**Dokumen acuan:** PRD v0.9, ERD versi 3 (`erd-peduli-lingkungan.md`), daftar 26 UI (Tahap 1 = 16 layar), desain Stitch.

---

## 1. Tech Stack

| Lapisan                     | Pilihan                                  | Catatan                                                              |
| --------------------------- | ---------------------------------------- | -------------------------------------------------------------------- |
| Aplikasi                    | **Flutter (Dart)**                       | Keputusan tim                                                        |
| Database, autentikasi, foto | **Supabase** (PostgreSQL, Auth, Storage) | Keputusan tim                                                        |
| Peta                        | OpenStreetMap lewat `flutter_map`        | Untuk "Pilih di peta". "Buka di peta" cukup membuka tautan eksternal |
| Kontrol versi               | GitHub                                   | Satu repo bersama                                                    |

**Paket Flutter yang disarankan** (pakai versi terbaru di pub.dev dan cek kompatibilitasnya sebelum dikunci):

| Kebutuhan                                  | Paket                                                                                                                               |
| ------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| Koneksi Supabase                           | `supabase_flutter`                                                                                                                  |
| Navigasi                                   | `go_router`                                                                                                                         |
| State management                           | `provider` (sederhana). Sesuaikan dengan yang diajarkan di mata kuliah, lalu **pilih satu dan pakai seragam**                       |
| Font                                       | `google_fonts` (Newsreader dan Source Sans 3)                                                                                       |
| Ambil foto                                 | `image_picker`                                                                                                                      |
| Pilih file PDF proposal                    | `file_picker`                                                                                                                       |
| Pengingat H-1 (notifikasi lokal terjadwal) | `flutter_local_notifications`, beserta paket pendukungnya (misalnya `timezone`). Ikuti dokumentasi paket untuk izin Android dan iOS |
| Peta                                       | `flutter_map`, `latlong2`                                                                                                           |
| Buka tautan peta                           | `url_launcher`                                                                                                                      |
| Format tanggal Indonesia                   | `intl`                                                                                                                              |

---

## 2. Token Desain (dari Stitch, arah Tanah & Daun)

Dipakai di `ThemeData` supaya semua layar seragam.

| Token      | Nilai     | Dipakai untuk                            |
| ---------- | --------- | ---------------------------------------- |
| bone       | `#F6F1E7` | Latar layar                              |
| cardTint   | `#EDE6D6` | Kartu dan panel                          |
| forest     | `#1F4D3A` | Judul aksen, navigasi aktif, tag aktif   |
| ink        | `#1E2A24` | Teks utama                               |
| muted      | `#5A645D` | Teks pendukung                           |
| border     | `#8A8372` | Border input                             |
| terracotta | `#B04426` | **Satu** aksi utama per layar            |
| brick      | `#9E3B22` | Error dan status ditolak atau dibatalkan |
| introTint  | `#E3EADF` | Panel pengantar di Form Usulan           |

Radius: kartu 12, tombol dan input 8, tag status 4. Font judul **Newsreader** (sesuai tema Stitch), teks **Source Sans 3**.

---

## 3. Struktur Proyek Flutter

Dikelompokkan per fitur supaya tiap anggota bekerja di folder berbeda dan jarang bentrok di Git.

```text
lib/
  main.dart
  core/
    theme/            token warna, font, ThemeData
    router/           go_router, penjaga akses per peran
    supabase/         inisialisasi klien
    widgets/          komponen bersama: DateStamp, StatusTag, tombol, kolom form, BottomNav, RencanaBiaya, Pilih di peta
  features/
    auth/             splash, login, register, kelola pengguna (khusus Admin)
    events/           beranda, daftar event, detail event, form buat/edit event
    proposals/        form usulan, usulan saya, usulan masuk, detail usulan, formulir persetujuan
    documentation/    upload dokumentasi
    profile/          profil
    notifications/    pusat notifikasi, pengingat event
    (tiap fitur: models/, data/ (repository), screens/, widgets/)
docs/                 PRD, ERD, rencana ini, tangkapan layar desain
```

### Pemetaan Frame Desain Stitch ke Layar Aplikasi

Desain di Stitch berjumlah sekitar 38 frame setelah perubahan peran Admin karena memuat varian peran dan kondisi. Di kode, varian itu menjadi **satu layar dengan beberapa kondisi**, bukan layar terpisah.

| Layar di kode           | Frame desain            | Catatan                                                                                                                                                                                                                                                                                               |
| ----------------------- | ----------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Splash, Login, Register | 1, 2, 3                 | Tidak ada kolom kode pengurus. Frame F6 (kode salah) dihapus                                                                                                                                                                                                                                          |
| Beranda                 | 4, F1                   | Isi dan navigasi menyesuaikan peran. Lonceng hanya untuk Anggota                                                                                                                                                                                                                                      |
| Daftar Event            | 5, F12, F9, F11a, F11b  | Navigasi menyesuaikan peran. F9 kosong, F11a memuat, F11b error                                                                                                                                                                                                                                       |
| Detail Event            | 6, F15, F3, F2, F14, F5 | Kondisi: Anggota belum daftar (6), Anggota terdaftar Akan Datang (F15), Anggota terdaftar Berlangsung (F3), Pengurus Akan Datang (F2), Pengurus Berlangsung (F14). F5 adalah dialog batalkan. **Tidak ada frame khusus untuk status Selesai**: tampilannya sama dengan Berlangsung dengan tag Selesai |
| Form Event              | 8, F7                   | Satu form untuk buat dan edit                                                                                                                                                                                                                                                                         |
| Daftar Usulan Masuk     | 9, F10a                 | F10a kosong                                                                                                                                                                                                                                                                                           |
| Detail Usulan           | 10, F4                  | F4 adalah sheet tolak                                                                                                                                                                                                                                                                                 |
| Formulir Persetujuan    | 14, S1                  | S1 adalah dialog sukses                                                                                                                                                                                                                                                                               |
| Form Ajukan Usulan      | 11, S2, S3              | S2 error unggah, S3 file terpilih                                                                                                                                                                                                                                                                     |
| Usulan Saya             | 12, F10b                | F10b kosong                                                                                                                                                                                                                                                                                           |
| Dokumentasi Event       | 13, F8                  | Satu layar untuk dua peran. Kolom estimasi sampah hanya untuk Pengurus                                                                                                                                                                                                                                |
| Notifikasi              | 15, S4                  | S4 kosong. Hanya untuk Anggota                                                                                                                                                                                                                                                                        |
| Profil                  | 7, F13, F16             | Tag peran dan navigasi menyesuaikan peran. F16 adalah versi Admin dengan kartu "Kelola Pengguna"                                                                                                                                                                                                      |
| Kelola Pengguna         | 26, F17                 | Khusus Admin, dibuka dari Profil. F17 adalah dialog konfirmasi ubah peran                                                                                                                                                                                                                             |

Navigasi bawah: Anggota memakai Beranda, Event, Usulan, Profil. Pengurus dan Admin memakai Beranda, Event, **Usulan Masuk**, Profil.

---

## 4. Pembagian Paket Kerja (Usulan)

Tidak ada peran tetap. Pekerjaan dibagi menjadi **lima paket** dengan beban yang diusahakan setara, dan setiap anggota memegang satu paket. Bobot dihitung kasar hanya untuk pemerataan: 1 = layar sederhana, 3 = layar dengan banyak logika. Pekerjaan non-layar (database, tema, komponen bersama, uji) ikut dihitung.

| Paket                                     | Usulan pemegang | Isi                                                                                                                                                                                                                                                                | Layar                                                                                             | Bobot |
| ----------------------------------------- | --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------- | ----- |
| 1. Backend dan Autentikasi                | Rafi            | Proyek Supabase, skema, aturan akses, pemicu pendaftaran (4). Tabel notifikasi, fungsi setujui dan tolak usulan, bucket proposal (3). Peran Admin: migrasi, fungsi `ubah_peran` dan `daftar_pengguna`, catatan riwayat (1,5). **Tujuh poin pertama sudah selesai** | 2 Login, 3 Register, 26 Kelola Pengguna                                                           | 14,5  |
| 2. Fondasi dan Tampilan Utama             | Mahsyuri        | Proyek Flutter, tema Tanah & Daun, komponen bersama (3). Router dengan penjaga akses per peran (1). Komponen "Pilih di peta" (2)                                                                                                                                   | 1 Splash, 4 Beranda (dengan lencana lonceng), 7 Profil (dengan kartu Kelola Pengguna untuk Admin) | 11,5  |
| 3. Event                                  | Raffa           | Pencarian dan daftar event, detail event, RSVP, buat, ubah, dan batalkan event, rencana biaya di layar event, titik masuk Dokumentasi di Detail Event (tombol untuk Anggota terdaftar, kartu untuk Pengurus). Pengingat H-1 lokal setelah RSVP (2)                 | 5 Daftar Event, 6 Detail Event, 8 Form Buat/Edit Event                                            | 11,5  |
| 4. Usulan                                 | Andika          | Alur usulan dari pengajuan, unggah proposal, sampai persetujuan lewat formulir atau penolakan dengan alasan                                                                                                                                                        | 9 Daftar Usulan Masuk, 10 Detail Usulan, 11 Form Ajukan Usulan, 14 Formulir Persetujuan           | 12    |
| 5. Dokumentasi, Notifikasi, dan Pendukung | Kevin           | Unggah foto sebelum dan sesudah (satu layar untuk dua peran), estimasi sampah, komponen Rencana Biaya (1,5), Pusat Notifikasi, rencana uji, dan dokumentasi proyek (PRD, change log, laporan) (3)                                                                  | 12 Status Usulan Saya, 13 Upload Dokumentasi, 15 Pusat Notifikasi                                 | 11,5  |

Total sekitar 61 poin, rata-rata 12,2 per orang. Paket 1 paling besar (14,5), tetapi 7 poin di antaranya sudah selesai. Selisih lainnya wajar untuk perkiraan kasar. **Nama pemegang hanya usulan**, silakan tukar antar paket selama kelima paket tetap terbagi habis.

**Ketergantungan antar paket**

- **Paket 1 (Supabase) dan Paket 2 (tema, komponen bersama, router) harus selesai lebih dulu** (Fase 0). Paket lain boleh membuat kerangka layarnya sambil menunggu, lalu memasang tema begitu siap.
- **Komponen "Pilih di peta" (Paket 2)** dibutuhkan layar 8 (Paket 3) dan layar 11 (Paket 4). **Komponen Rencana Biaya (Paket 5)** dibutuhkan layar 8, 11, dan 14, dan ditampilkan di layar 6 dan 10. Sampai komponen itu selesai, kolom lokasi memakai teks saja (koordinat boleh kosong di ERD) dan kolom biaya memakai tiga kolom angka sederhana.
- **Fungsi setujui dan tolak usulan (Paket 1)** dibutuhkan layar 10 dan 14 (Paket 4). Sampai fungsi itu siap, Paket 4 mengerjakan tampilan dengan data contoh.
- **Router dan penjaga akses (Paket 2) mengenal tiga peran:** layar Pengurus terbuka untuk Pengurus dan Admin, sedangkan layar 26 hanya untuk Admin. Fungsi `ubah_peran` dan `daftar_pengguna` sudah tersedia di database.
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

### Fase 1: Autentikasi dan Peran (FR-01, FR-02, FR-19, FR-20, FR-27, FR-28)

Layar 1, 2, 3, tombol Keluar di 7, dan layar 26 (Kelola Pengguna) beserta dialog konfirmasi ubah peran.

**Selesai jika:** pendaftar baru selalu menjadi Anggota (peran yang dikirim aplikasi diabaikan server), serta login dan logout berfungsi. Admin dapat melihat daftar pengguna beserta email, mencari, mempromosikan Anggota menjadi Pengurus, dan menurunkannya; Anggota dan Pengurus tidak bisa melakukannya. Admin tidak bisa mengubah perannya sendiri maupun Admin lain, dan setiap perubahan tercatat di riwayat peran. Anggota **tidak bisa** membuka layar Pengurus maupun layar Admin, termasuk lewat panggilan langsung ke database.

### Fase 2: Event (FR-03, FR-09, FR-10, FR-15, FR-23)

Layar 4, 5, 6, 8 (mode buat dan edit), dialog batalkan, dan komponen Rencana Biaya.

**Selesai jika:** Pengurus bisa membuat, mengubah, dan membatalkan event, termasuk mengisi rencana biaya (total otomatis) dan sumber dana. Anggota bisa mencari, memfilter, dan melihat detail event beserta rencana biayanya. Status Akan Datang, Berlangsung, Selesai, dan Dibatalkan tampil benar sesuai tanggal dan jam.

### Fase 3: Usulan (FR-04, FR-05, FR-06, FR-07, FR-22, FR-23, FR-24)

Layar 9, 10, 11, 12, 14, dialog tolak, dan pemilih file PDF.

**Selesai jika:** Anggota bisa mengirim usulan lengkap dengan proposal PDF, rencana biaya, dan sumber dana. File yang bukan PDF atau lebih dari 5 MB ditolak dengan pesan error. Pengurus bisa membuka proposal, menolak dengan alasan wajib, atau menyetujui lewat Formulir Persetujuan, yang membuat event sesuai isi formulir. Anggota lain tidak bisa membuka proposal milik orang lain. Anggota melihat status dan alasan penolakan.

### Fase 4: RSVP dan Dokumentasi (FR-11, FR-13, FR-14)

Tombol daftar dan titik masuk Dokumentasi di layar 6, layar 13.

**Selesai jika:** Anggota bisa mendaftar dan tidak bisa mendaftar dua kali atau melebihi kuota. Peserta bisa mengunggah foto sebelum dan sesudah. Pengurus bisa mengisi estimasi sampah.

### Fase 5: Notifikasi dan Pengingat (FR-08, FR-12, FR-25)

Layar 15, lencana lonceng di layar 4, dan pengingat lokal setelah RSVP.

**Selesai jika:** setelah usulan disetujui atau ditolak, pengaju menemukan notifikasinya (dengan catatan atau alasan) di Pusat Notifikasi, lencana turun setelah dibuka, dan pengguna hanya melihat notifikasi miliknya. Setelah RSVP, pengingat H-1 terjadwal dan muncul di perangkat, serta layar 6 menampilkan "Pengingat aktif". Keterbatasan yang diterima: pengingat tidak otomatis menyesuaikan jika event diubah atau dibatalkan, dan notifikasi di Pusat Notifikasi hanya terlihat saat aplikasi dibuka.

### Fase 6: Penyempurnaan

- State kosong, loading, dan error di semua layar daftar.
- Fitur Low yang tersisa: FR-16 (galeri dampak), FR-17 (profil), dan layar Lupa Password.
- FR-26 (realisasi biaya) hanya jika waktu memungkinkan.

**Selesai jika:** semua FR High dan Medium lolos uji silang.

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
