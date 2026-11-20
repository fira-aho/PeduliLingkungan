# Panduan Memulai untuk Anggota Tim: Peduli Lingkungan

Panduan ini untuk anggota yang baru membuka proyek. Ikuti **Bagian A** satu kali, lalu baca **Bagian B** dan **Bagian C** sebelum mulai mengerjakan paketmu.

Dokumen acuan (ada di folder `docs/`): PRD, ERD, dan rencana pengembangan. Baca rencana pengembangan bagian 4 (paket kerja) dan bagian 5 (fase) lebih dulu.

---

## Bagian A: Persiapan satu kali

### Yang perlu terpasang

Flutter, Git, Google Chrome, dan satu editor (Android Studio atau VS Code). Cek di terminal:

```text
flutter --version
git --version
```

### Langkah 1: Minta akses dari Rafi

Kirim ke Rafi: nama akun GitHub-mu. Rafi akan menambahkanmu sebagai **collaborator** repo (tanpa ini kamu tidak bisa mengirim pekerjaanmu). Terima undangannya lewat email atau halaman GitHub.

### Langkah 2: Ambil proyek

Simpan proyek **di luar folder OneDrive, Documents, Desktop, dan Downloads**, misalnya `C:\dev`. Folder yang disinkronkan OneDrive memperlambat Flutter dan bisa merusak berkas Git.

Kalau **belum pernah clone**:

```text
mkdir C:\dev
cd C:\dev
git clone URL-REPO
cd pedulilingkungan
```

(`URL-REPO` disalin dari tombol hijau **Code** di halaman repo GitHub.)

Kalau **sudah pernah clone**:

```text
cd C:\dev\pedulilingkungan
git checkout main
git pull
```

Lalu, di kedua kasus:

```text
git status
flutter pub get
```

`git status` harus menampilkan "On branch main" dan "working tree clean".

### Langkah 3: Buat `env.json` (kunci Supabase)

1. Minta **URL** dan **kunci publishable** Supabase dari Rafi lewat **chat pribadi** (jangan lewat grup publik atau GitHub).
2. Di editor, buat berkas `env.json` di folder utama proyek (sejajar `pubspec.yaml`), isinya:

```text
{
  "SUPABASE_URL": "https://xxxx.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_xxxxxxxx"
}
```

3. Pastikan Git mengabaikannya:

```text
git check-ignore -v env.json
git status
```

Perintah pertama harus menampilkan aturan dari `.gitignore`. Pada `git status`, `env.json` **tidak boleh muncul**. Kalau muncul, berhenti dan tanya Rafi.

**Aturan keras:** jangan pernah commit `env.json`, jangan menulis kunci di kode, dan jangan memakai kunci berawalan `sb_secret_` di mana pun.

### Langkah 4: Jalankan aplikasi

```text
flutter run -d chrome --web-port=5000 --dart-define-from-file=env.json
```

`--web-port=5000` membuat alamat aplikasi tetap sama setiap kali dijalankan, sehingga sesi login biasanya bertahan. Yang harus muncul: **halaman Masuk** dengan tema hijau dan krem. Di Android Studio, isi *Additional run args* dengan `--web-port=5000 --dart-define-from-file=env.json`.

Tekan F12 di Chrome lalu pilih tampilan HP (sekitar 390 x 844) supaya terlihat seperti aslinya.

### Langkah 5: Buat akun ujimu

Daftar di aplikasi dengan email apa saja (tidak perlu email asli). Itu menjadi akun **Anggota**. Untuk menguji fitur **Pengurus**, minta Rafi (Admin) mengubah peran akunmu menjadi Pengurus: lewat layar Kelola Pengguna di aplikasi setelah layar itu jadi, atau sementara lewat dashboard Supabase. Tidak ada kode pengurus.

### Langkah 6: Buat branch paketmu

```text
git checkout main
git pull
git checkout -b feature/nama-branchmu
git branch
```

| Paket | Usulan pemegang | Nama branch |
| --- | --- | --- |
| 2. Fondasi dan Tampilan Utama | Mahsyuri | `feature/foundation-ui` |
| 3. Event | Raffa | `feature/event` |
| 4. Usulan | Andika | `feature/usulan` |
| 5. Dokumentasi, Notifikasi, dan Pendukung | Kevin | `feature/dokumentasi-notifikasi` |

Tanda bintang di `git branch` harus ada di branch-mu. Kerjakan hanya di branch itu, tidak pernah langsung di `main`.

---

## Bagian B: Aturan kerja bersama

1. **Satu folder, satu pemilik.** Kamu hanya mengubah folder `lib/features/<fitur-paketmu>/`. Kalau perlu mengubah folder lain, ubahnya lewat pemegang paket itu.
2. **File yang dijaga (jangan diubah tanpa izin):**
   - `lib/core/theme/`, `lib/core/router/`, `lib/core/widgets/`: pemegang Paket 2.
   - `lib/features/auth/` dan folder `supabase/`: Rafi.
   - `lib/main.dart` dan `pubspec.yaml`: titik bentrok. Kalau perlu menambah paket atau mengubah `main.dart`, kabari grup dulu dan buat PR kecil khusus untuk itu.
3. **Skema database tidak diubah sendiri.** Kalau butuh kolom, tabel, atau aturan akses baru, minta Rafi.
4. **Pull request kecil dan sering.** Satu PR untuk satu hal (misalnya "model dan repository Event"), bukan satu PR raksasa di akhir. PR kecil mudah diperiksa dan jarang bentrok.
5. **Ambil perubahan terbaru secara rutin.** Setiap mulai bekerja (dan sebelum membuat PR), di branch-mu:

```text
git pull origin main
```

6. **Tema dan komponen.** Semua warna, font, dan radius dari `core/theme`. Dari desain Stitch ambil **hanya tata letak dan teks**, bukan warna atau ukuran dari tema Stitch.
7. **Uji silang.** Paket diuji pemegang paket berikutnya sebelum digabung (Paket 2 oleh Paket 3, Paket 3 oleh Paket 4, Paket 4 oleh Paket 5, Paket 5 oleh Rafi). Gunakan kriteria "selesai jika" di rencana pengembangan, dan coba sebagai **Anggota dan Pengurus**.
8. **Template prompt agen** ada di rencana pengembangan bagian 7. Beri agen satu tugas kecil per prompt, dan **periksa hasilnya** sebelum commit. Kode hasil AI tetap harus kamu pahami, karena bisa ditanyakan dosen.

---

## Bagian C: Boleh dikerjakan berbarengan? Urutannya bagaimana?

**Ya, kelima paket bisa berjalan berbarengan**, karena tiap paket punya folder sendiri. Yang perlu diatur hanya beberapa hal yang saling bergantung.

### Urutan di dalam paketmu (berlaku untuk semua)

1. **Model dan repository dulu** (lapisan data). Ini tidak bergantung pada paket lain dan bisa mulai hari pertama.
2. **Layar** setelah komponen bersama tersedia.
3. **Kondisi kosong, memuat, dan error** terakhir.

### Yang bisa dimulai sekarang vs yang harus menunggu

| Paket | Bisa mulai sekarang | Menunggu |
| --- | --- | --- |
| 2. Fondasi dan Tampilan Utama | **Komponen bersama versi 1** (DateStamp, StatusTag, navigasi bawah), router dengan penjaga akses, komponen "Pilih di peta" | Tidak menunggu siapa pun |
| 3. Event | Model dan repository Event (daftar, detail, buat, ubah, batalkan, RSVP) | Komponen bersama (untuk layar), komponen Rencana Biaya (untuk form) |
| 4. Usulan | Model dan repository Usulan (unggah proposal ke penyimpanan, daftar usulan, panggil fungsi setujui dan tolak) | Komponen bersama, Rencana Biaya, dan "Pilih di peta" (untuk form) |
| 5. Dokumentasi, Notifikasi, Pendukung | **Komponen Rencana Biaya**, model dan repository Notifikasi dan Dokumentasi, rencana uji | Komponen bersama (untuk layar) |

### Dua komponen yang sebaiknya selesai paling awal

Banyak layar bergantung pada keduanya, jadi dahulukan dan gabungkan lewat PR kecil:

1. **Komponen bersama versi 1** (Paket 2): DateStamp, StatusTag, navigasi bawah per peran.
2. **Komponen Rencana Biaya** (Paket 5): dipakai form event, form usulan, dan formulir persetujuan.

Sampai keduanya digabung ke `main`, pemegang paket lain mengerjakan lapisan data dulu. Layar bisa dibangun dengan komponen sementara, lalu diganti begitu komponen resmi tersedia.

### Menjalankan layarmu sebelum router ada

Router belum ada, jadi layarmu belum punya jalan masuk dari aplikasi. **Jangan ubah `main.dart`.** Setiap anggota membuat **satu berkas masuk pribadi** di folder `lib/dev/`. Berkas itu meniru `main.dart`, tetapi layar pertamanya adalah layar yang sedang kamu kerjakan. Berkas ini **tidak pernah di-commit**, karena folder `lib/dev/` ada di `.gitignore`.

**Nama berkas ditetapkan, satu per anggota:**

| Anggota | Berkas pribadi |
| --- | --- |
| Rafi | `lib/dev/main_dev_rafi.dart` |
| Mahsyuri | `lib/dev/main_dev_mahsyuri.dart` |
| Raffa | `lib/dev/main_dev_raffa.dart` |
| Andika | `lib/dev/main_dev_andika.dart` |
| Kevin | `lib/dev/main_dev_kevin.dart` |

Satu berkas cukup untuk semua layarmu. Saat berpindah dari satu layar ke layar lain, cukup ubah baris `home:` di berkasmu sendiri, karena berkas itu hanya milikmu.

**Langkah memakainya:**

1. Pastikan `.gitignore` sudah memuat `lib/dev/`:

```text
Select-String -Path .gitignore -Pattern "lib/dev"
```

Harus menampilkan satu baris. Kalau kosong, minta Rafi menambahkannya (lihat catatan di akhir dokumen) dan jangan lanjut dulu.

2. Minta agen membuat berkasnya. Ganti `NAMA` dengan namamu (huruf kecil) dan `NAMA-LAYAR` dengan layar yang sedang kamu kerjakan:

```text
Baca lib/main.dart. Buat lib/dev/main_dev_NAMA.dart yang meniru main.dart (inisialisasi Supabase, AuthController, tema) tetapi properti home langsung membuka layar NAMA-LAYAR. Jangan mengubah main.dart maupun file lain.
```

3. Pastikan Git mengabaikannya:

```text
git check-ignore -v lib/dev/main_dev_NAMA.dart
```

Harus menampilkan aturan `lib/dev/` dari `.gitignore`.

4. Jalankan:

```text
flutter run -d chrome -t lib/dev/main_dev_NAMA.dart --web-port=5000 --dart-define-from-file=env.json
```

5. **Sebelum setiap `git add`, jalankan `git status`.** Folder `lib/dev/` tidak boleh muncul. Kalau muncul, berhenti dan jangan `git add`.

Setelah router digabung ke `main`, berkas ini tidak diperlukan lagi dan boleh dihapus.

### Batasan Chrome yang perlu diketahui

Pengingat H-1 (notifikasi lokal) tidak berjalan di Chrome, dan fitur kamera dan berkas terbatas di web. Bagian itu baru bisa diuji di HP sungguhan lewat kabel USB.

---

## Kalau ada yang tersangkut

| Masalah | Yang dilakukan |
| --- | --- |
| `git status` menampilkan `env.json` | Berhenti. Jangan `git add`. Pastikan `.gitignore` memuat `env.json` |
| Aplikasi menampilkan error "env.json belum dimuat" | Jalankan dengan `--dart-define-from-file=env.json` |
| Tidak bisa `git push` (izin ditolak) | Belum menjadi collaborator. Minta Rafi |
| Konflik saat `git pull origin main` | Jangan panik, kirim tampilan konfliknya ke grup atau ke Claude, jangan memilih sembarang versi |
| Layarmu butuh kolom atau tabel baru | Minta Rafi, jangan mengubah database sendiri |
| Error dari fungsi database | Salin pesan lengkapnya, kirim ke Rafi |

---

## Catatan untuk Rafi: sebelum tim mulai

1. **Tambahkan teman-teman sebagai collaborator** di GitHub: buka repo, lalu Settings, Collaborators, dan Add people.
2. **Tambahkan `lib/dev/` ke `.gitignore`:**

```text
git checkout main
git pull
git checkout -b chore/gitignore-dev
```

Tambahkan tiga baris ini di bagian paling bawah `.gitignore` lewat editor. Baris komentar hanya dokumentasi, dan yang bekerja adalah baris `lib/dev/` (semua nama di folder itu ikut diabaikan):

```text
# Berkas uji pribadi tiap anggota, jangan di-commit
# main_dev_rafi.dart, main_dev_mahsyuri.dart, main_dev_raffa.dart, main_dev_andika.dart, main_dev_kevin.dart
lib/dev/
```

Lalu:

```text
git check-ignore -v lib/dev/main_dev_rafi.dart
git status
git add .gitignore
git commit -m "Chore: abaikan lib/dev untuk uji pribadi anggota"
git push -u origin chore/gitignore-dev
```

Perintah `check-ignore` harus menampilkan aturan `lib/dev/`, dan `git status` hanya menampilkan `.gitignore`. Buat PR, gabungkan, lalu:

```text
git checkout main
git pull
git branch -d chore/gitignore-dev
```

3. **Bagikan URL dan kunci publishable Supabase** lewat chat pribadi. Saat ada yang butuh akses Pengurus, ubah perannya (peran Admin hanya milikmu dan tidak dibagikan).