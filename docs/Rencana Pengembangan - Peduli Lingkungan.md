# ERD dan Struktur Data: Peduli Lingkungan

Dokumen ini disesuaikan dengan **PRD v0.9**: peran Anggota, Pengurus, dan Admin (promosi peran oleh Admin), alur usulan dengan proposal dan rencana biaya, formulir persetujuan, notifikasi, dan dokumentasi dampak.

**Backend:** Supabase (PostgreSQL), keputusan tim. Struktur tabel tidak bergantung pada bahasa aplikasi (Flutter).

---

## 1. Diagram ERD

```mermaid
erDiagram
    PROFILES ||--o{ USULAN_EVENT : "mengajukan"
    PROFILES ||--o{ USULAN_EVENT : "meninjau"
    PROFILES ||--o{ EVENT : "membuat"
    PROFILES ||--o{ PARTISIPASI : "mengikuti"
    PROFILES ||--o{ DOKUMENTASI : "mengunggah"
    PROFILES ||--o{ NOTIFIKASI : "menerima"
    EVENT ||--o{ PARTISIPASI : "memiliki"
    EVENT ||--o{ DOKUMENTASI : "memiliki"
    USULAN_EVENT |o--o| EVENT : "menjadi"
    USULAN_EVENT |o--o{ NOTIFIKASI : "terkait"
    PROFILES ||--o{ RIWAYAT_PERAN : "mengubah"
    PROFILES ||--o{ RIWAYAT_PERAN : "diubah"

    PROFILES {
        uuid id PK
        text nama_lengkap
        text role
        timestamp dibuat_pada
    }
    RIWAYAT_PERAN {
        uuid id PK
        uuid admin_id FK
        uuid user_id FK
        text dari_peran
        text ke_peran
        timestamp dibuat_pada
    }
    USULAN_EVENT {
        uuid id PK
        uuid pengaju_id FK
        text judul
        text lokasi_teks
        float lat
        float lng
        date tanggal_diusulkan
        text alasan
        text proposal_path
        text proposal_nama_file
        int biaya_peralatan
        int biaya_konsumsi
        int biaya_lainnya
        text sumber_dana
        text status
        text alasan_penolakan
        text catatan_persetujuan
        uuid ditinjau_oleh FK
        timestamp ditinjau_pada
        timestamp dibuat_pada
    }
    EVENT {
        uuid id PK
        uuid dibuat_oleh FK
        uuid usulan_id FK
        text judul
        text deskripsi
        text lokasi_teks
        float lat
        float lng
        date tanggal
        time jam_mulai
        time jam_selesai
        int kuota
        text perlengkapan
        int biaya_peralatan
        int biaya_konsumsi
        int biaya_lainnya
        text sumber_dana
        boolean dibatalkan
        float estimasi_sampah_kg
        timestamp dibuat_pada
        timestamp diubah_pada
    }
    PARTISIPASI {
        uuid id PK
        uuid event_id FK
        uuid user_id FK
        timestamp dibuat_pada
    }
    DOKUMENTASI {
        uuid id PK
        uuid event_id FK
        uuid diunggah_oleh FK
        text jenis
        text foto_url
        timestamp dibuat_pada
    }
    NOTIFIKASI {
        uuid id PK
        uuid user_id FK
        text jenis
        text judul
        text isi
        uuid usulan_id FK
        uuid event_id FK
        boolean dibaca
        timestamp dibuat_pada
    }
```

---

## 2. Kamus Data Tabel

### PROFILES

Data pengguna. Email dan password disimpan oleh sistem autentikasi (bukan di tabel ini).

| Kolom        | Tipe      | Keterangan                                                                                                                                                                                                    |
| ------------ | --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| id           | uuid (PK) | Sama dengan id akun di sistem autentikasi                                                                                                                                                                     |
| nama_lengkap | text      | Diisi saat registrasi, bisa diubah di Profil                                                                                                                                                                  |
| role         | text      | `anggota`, `pengurus`, atau `admin`. Semua akun baru `anggota`. **Tidak boleh diubah langsung oleh pengguna**: hanya lewat fungsi `ubah_peran` (Admin), kecuali Admin pertama yang dibuat manual di dashboard |
| dibuat_pada  | timestamp | Waktu akun dibuat                                                                                                                                                                                             |

### RIWAYAT_PERAN

Catatan perubahan peran (FR-29). Diisi otomatis oleh fungsi `ubah_peran`, hanya bisa dibaca Admin.

| Kolom                | Tipe                    | Keterangan                                             |
| -------------------- | ----------------------- | ------------------------------------------------------ |
| id                   | uuid (PK)               |                                                        |
| admin_id             | uuid (FK, boleh kosong) | Admin yang mengubah. Kosong jika akunnya kelak dihapus |
| user_id              | uuid (FK, boleh kosong) | Pengguna yang perannya diubah                          |
| dari_peran, ke_peran | text                    | `anggota`, `pengurus`, atau `admin`                    |
| dibuat_pada          | timestamp               |                                                        |

### USULAN_EVENT

| Kolom                                          | Tipe                     | Keterangan                                                                                      |
| ---------------------------------------------- | ------------------------ | ----------------------------------------------------------------------------------------------- |
| id                                             | uuid (PK)                |                                                                                                 |
| pengaju_id                                     | uuid (FK)                | Anggota yang mengajukan                                                                         |
| judul                                          | text                     |                                                                                                 |
| lokasi_teks                                    | text                     | Alamat atau titik kumpul                                                                        |
| lat, lng                                       | float (boleh kosong)     | Koordinat dari "Pilih di peta"                                                                  |
| tanggal_diusulkan                              | date                     |                                                                                                 |
| alasan                                         | text                     | Alasan atau urgensi                                                                             |
| proposal_path                                  | text                     | Lokasi file proposal di bucket penyimpanan privat. **Wajib**                                    |
| proposal_nama_file                             | text                     | Nama file asli, untuk ditampilkan di kartu proposal                                             |
| biaya_peralatan, biaya_konsumsi, biaya_lainnya | int                      | Estimasi dalam rupiah, tidak boleh negatif, default 0. Total dihitung di aplikasi atau tampilan |
| sumber_dana                                    | text                     | `kas_komunitas`, `sponsor`, `donasi`, atau `swadaya`. Hanya label informasi                     |
| status                                         | text                     | `menunggu`, `disetujui`, atau `ditolak`                                                         |
| alasan_penolakan                               | text (boleh kosong)      | Wajib diisi jika ditolak                                                                        |
| catatan_persetujuan                            | text (boleh kosong)      | Catatan Pengurus untuk pengaju saat menyetujui                                                  |
| ditinjau_oleh                                  | uuid (FK, boleh kosong)  | Pengurus yang memutuskan                                                                        |
| ditinjau_pada                                  | timestamp (boleh kosong) |                                                                                                 |
| dibuat_pada                                    | timestamp                | Dipakai untuk "Diajukan pada"                                                                   |

Estimasi biaya pada usulan **tidak diubah** saat persetujuan. Versi yang disesuaikan Pengurus disimpan di tabel EVENT, sehingga riwayat estimasi awal tetap ada.

### EVENT

| Kolom                                          | Tipe                          | Keterangan                                               |
| ---------------------------------------------- | ----------------------------- | -------------------------------------------------------- |
| id                                             | uuid (PK)                     |                                                          |
| dibuat_oleh                                    | uuid (FK)                     | Harus berperan Pengurus atau Admin                       |
| usulan_id                                      | uuid (FK, unik, boleh kosong) | Terisi jika event berasal dari usulan yang disetujui     |
| judul                                          | text                          |                                                          |
| deskripsi                                      | text                          | Untuk event dari usulan, awalnya diisi dari `alasan`     |
| lokasi_teks                                    | text                          |                                                          |
| lat, lng                                       | float (boleh kosong)          |                                                          |
| tanggal                                        | date                          |                                                          |
| jam_mulai, jam_selesai                         | time                          | **Wajib**                                                |
| kuota                                          | int (boleh kosong)            | Kosong berarti tanpa batas                               |
| perlengkapan                                   | text (boleh kosong)           |                                                          |
| biaya_peralatan, biaya_konsumsi, biaya_lainnya | int                           | Rencana biaya dalam rupiah, default 0                    |
| sumber_dana                                    | text                          | `kas_komunitas`, `sponsor`, `donasi`, atau `swadaya`     |
| dibatalkan                                     | boolean                       | Default `false`. Hanya status "Dibatalkan" yang disimpan |
| estimasi_sampah_kg                             | float (boleh kosong)          | Diisi Pengurus (FR-14)                                   |
| dibuat_pada, diubah_pada                       | timestamp                     |                                                          |

**Status tampil dihitung otomatis, bukan disimpan:**

- `dibatalkan = true` → **Dibatalkan**
- Sekarang sebelum waktu mulai → **Akan Datang**
- Sedang dalam rentang tanggal dan jam → **Berlangsung**
- Sudah lewat → **Selesai**

Realisasi biaya (FR-26) belum ada di tabel ini. Kolomnya ditambahkan saat fitur itu dikerjakan.

### PARTISIPASI

RSVP anggota ke event.

| Kolom       | Tipe      | Keterangan |
| ----------- | --------- | ---------- |
| id          | uuid (PK) |            |
| event_id    | uuid (FK) |            |
| user_id     | uuid (FK) |            |
| dibuat_pada | timestamp |            |

Pasangan `event_id` dan `user_id` harus unik, supaya satu orang tidak bisa mendaftar dua kali.

### DOKUMENTASI

Foto before-after. Satu orang punya paling banyak satu foto sebelum dan satu foto sesudah per event.

| Kolom         | Tipe      | Keterangan                                                                                                           |
| ------------- | --------- | -------------------------------------------------------------------------------------------------------------------- |
| id            | uuid (PK) |                                                                                                                      |
| event_id      | uuid (FK) |                                                                                                                      |
| diunggah_oleh | uuid (FK) |                                                                                                                      |
| jenis         | text      | `sebelum` atau `sesudah`                                                                                             |
| foto_url      | text      | Lokasi file di bucket `dokumentasi` (bukan tautan publik). Untuk menampilkan foto, aplikasi membuat tautan sementara |
| dibuat_pada   | timestamp |                                                                                                                      |

Kombinasi `event_id`, `diunggah_oleh`, dan `jenis` harus unik.

### NOTIFIKASI

Notifikasi dalam aplikasi untuk Pusat Notifikasi (FR-08, FR-25).

| Kolom       | Tipe                    | Keterangan                                           |
| ----------- | ----------------------- | ---------------------------------------------------- |
| id          | uuid (PK)               |                                                      |
| user_id     | uuid (FK)               | Penerima notifikasi                                  |
| jenis       | text                    | `usulan_disetujui` atau `usulan_ditolak`             |
| judul       | text                    | Contoh: "Usulanmu disetujui"                         |
| isi         | text                    | Berisi catatan persetujuan atau alasan penolakan     |
| usulan_id   | uuid (FK, boleh kosong) | Tautan ke usulan terkait                             |
| event_id    | uuid (FK, boleh kosong) | Tautan ke event yang terbit (untuk usulan disetujui) |
| dibaca      | boolean                 | Default `false`. Dasar lencana notifikasi            |
| dibuat_pada | timestamp               |                                                      |

**Pengingat H-1 tidak disimpan di tabel ini.** Pengingat dijadwalkan langsung di perangkat saat RSVP dan muncul sebagai notifikasi perangkat.

### Penyimpanan file (bukan tabel)

| Bucket        | Isi                              | Akses                                  |
| ------------- | -------------------------------- | -------------------------------------- |
| `proposal`    | File PDF proposal, maksimal 5 MB | **Privat**: hanya pengaju dan Pengurus |
| `dokumentasi` | Foto before-after                | Dapat dibaca pengguna yang masuk       |

---

## 3. Aturan Akses per Peran

Aturan ini menegakkan FR-19 di sisi database, bukan hanya di aplikasi.

| Tabel / Bucket    | Anggota                                                                                                                        | Pengurus                                                                                           | Admin                                                                        |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| PROFILES          | Lihat semua nama dan peran. Ubah **hanya nama sendiri**, tidak bisa mengubah `role`                                            | Sama dengan Anggota                                                                                | Sama dengan Anggota. Peran orang lain hanya diubah lewat fungsi `ubah_peran` |
| USULAN_EVENT      | Buat usulan atas namanya sendiri. Lihat **hanya usulan sendiri**                                                               | Lihat semua. Tidak membuat usulan. Perubahan status hanya lewat fungsi setujui dan tolak           | Sama dengan Pengurus                                                         |
| EVENT             | Lihat semua                                                                                                                    | Buat, ubah, dan batalkan. Isi estimasi sampah. Event dari usulan hanya dibuat lewat fungsi setujui | Sama dengan Pengurus                                                         |
| PARTISIPASI       | Daftar atas namanya sendiri, hanya jika event belum dibatalkan, belum selesai, dan kuota belum penuh. Lihat daftar peserta     | Sama dengan Anggota                                                                                | Sama dengan Anggota                                                          |
| DOKUMENTASI       | Unggah atas namanya sendiri, hanya jika sudah terdaftar di event itu dan event sudah dimulai dan tidak dibatalkan. Lihat semua | Unggah dan lihat semua                                                                             | Sama dengan Pengurus                                                         |
| NOTIFIKASI        | Baca dan tandai dibaca **hanya milik sendiri**. Tidak bisa membuat notifikasi dari aplikasi                                    | Sama dengan Anggota                                                                                | Sama dengan Anggota                                                          |
| RIWAYAT_PERAN     | Tidak ada akses                                                                                                                | Tidak ada akses                                                                                    | Hanya baca. Diisi oleh fungsi `ubah_peran`                                   |
| Bucket `proposal` | Unggah ke folder miliknya sendiri. Buka hanya file miliknya                                                                    | Buka semua file                                                                                    | Buka semua file                                                              |

**Registrasi:** aplikasi membuat akun dengan `nama_lengkap` pada data tambahan pendaftaran. Pemicu database `handle_new_user` membuat profil dengan peran `anggota`. Peran, kode, atau apa pun yang dikirim aplikasi untuk menentukan peran **diabaikan**. Peran Pengurus hanya diberikan oleh Admin, dan peran Admin hanya dibuat manual di dashboard database.

**Admin pertama** dibuat dengan perintah SQL manual di dashboard (lihat `supabase/05_admin_menggantikan_kode.sql`). Tidak ada jalan menjadi Admin dari aplikasi, karena fungsi `ubah_peran` hanya menerima peran `anggota` dan `pengurus`.

**Fungsi ubah peran** (satu kesatuan):

1. Memastikan pemanggil berperan Admin, peran baru adalah `anggota` atau `pengurus`, dan pengguna sasaran bukan diri sendiri maupun Admin lain.
2. Memastikan pengguna sasaran ada dan perannya benar-benar berubah.
3. Mengubah `role` pada PROFILES dan menambah satu baris RIWAYAT_PERAN.

**Fungsi daftar pengguna:** hanya untuk Admin. Mengembalikan id, nama, **email**, peran, dan tanggal bergabung. Ini satu-satunya jalan melihat email pengguna lain, sehingga email tidak terbuka untuk semua orang.

**Fungsi setujui usulan** (dijalankan sebagai satu kesatuan, berhasil seluruhnya atau tidak sama sekali):

1. Memastikan pemanggil berperan Pengurus atau Admin dan usulan masih berstatus `menunggu`.
2. Mengubah usulan menjadi `disetujui`, mengisi `ditinjau_oleh`, `ditinjau_pada`, dan `catatan_persetujuan`.
3. Membuat satu baris EVENT dari data Formulir Persetujuan (tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana), dengan judul dan lokasi disalin dari usulan serta `usulan_id` terisi.
4. Membuat satu baris NOTIFIKASI `usulan_disetujui` untuk pengaju.

**Fungsi tolak usulan** (juga satu kesatuan):

1. Memastikan pemanggil berperan Pengurus atau Admin, usulan berstatus `menunggu`, dan alasan penolakan tidak kosong.
2. Mengubah usulan menjadi `ditolak` beserta `alasan_penolakan`, `ditinjau_oleh`, dan `ditinjau_pada`.
3. Membuat satu baris NOTIFIKASI `usulan_ditolak` berisi alasannya untuk pengaju.

### Kontrak Fungsi untuk Aplikasi

Dipanggil dari Flutter dengan `supabase.rpc('nama_fungsi', params: {...})`.

| Fungsi            | Parameter                                                                                                                                                                                        | Hasil                                                                       | Siapa yang boleh |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------- | ---------------- |
| `tolak_usulan`    | `p_usulan_id` (uuid), `p_alasan` (text)                                                                                                                                                          | tidak ada                                                                   | Pengurus, Admin  |
| `setujui_usulan`  | `p_usulan_id`, `p_tanggal`, `p_jam_mulai`, `p_jam_selesai`, `p_kuota` (boleh kosong), `p_perlengkapan`, `p_biaya_peralatan`, `p_biaya_konsumsi`, `p_biaya_lainnya`, `p_sumber_dana`, `p_catatan` | id event yang terbit                                                        | Pengurus, Admin  |
| `daftar_pengguna` | tidak ada                                                                                                                                                                                        | daftar: `id`, `nama_lengkap`, `email`, `role`, `dibuat_pada` (terbaru dulu) | Admin            |
| `ubah_peran`      | `p_user_id` (uuid), `p_peran_baru` (`'anggota'` atau `'pengurus'`)                                                                                                                               | tidak ada                                                                   | Admin            |

Semua fungsi melempar pesan error berbahasa Indonesia, misalnya jika pemanggil tidak berhak, usulan sudah diputuskan, alasan penolakan kosong, atau (untuk `ubah_peran`) sasarannya diri sendiri, sesama Admin, atau perannya sudah sama. Aplikasi perlu menangkap error itu dan menampilkannya.

### Konvensi Penyimpanan File

| Bucket        | Pola lokasi file                                                        | Batas                 |
| ------------- | ----------------------------------------------------------------------- | --------------------- |
| `proposal`    | `<id-pengguna>/<nama-file>.pdf`                                         | PDF, maksimal 5 MB    |
| `dokumentasi` | `<id-event>/<id-pengguna>/<sebelum atau sesudah>.<jpg, png, atau webp>` | Gambar, maksimal 5 MB |

Karena kedua bucket privat, file ditampilkan lewat tautan sementara (signed URL), dan kolom `proposal_path` serta `foto_url` menyimpan **lokasi file di bucket**, bukan alamat yang bisa dibuka langsung. Pola lokasi di atas wajib diikuti, karena aturan akses file membaca id pengguna dari lokasi tersebut.

---

## 4. Pemetaan Functional Requirement ke Tabel

| FR                  | Tabel yang terlibat                                                   |
| ------------------- | --------------------------------------------------------------------- |
| FR-01, FR-02, FR-20 | PROFILES (+ sistem autentikasi)                                       |
| FR-18, FR-21        | Dihapus (kode pengurus dibatalkan)                                    |
| FR-27               | PROFILES (+ sistem autentikasi untuk email), fungsi `daftar_pengguna` |
| FR-28, FR-29        | PROFILES, RIWAYAT_PERAN, fungsi `ubah_peran`                          |
| FR-19               | Aturan akses (bagian 3)                                               |
| FR-03, FR-15        | EVENT                                                                 |
| FR-04, FR-07        | USULAN_EVENT                                                          |
| FR-05, FR-06        | USULAN_EVENT, NOTIFIKASI (fungsi tolak)                               |
| FR-24               | USULAN_EVENT, EVENT, NOTIFIKASI (fungsi setujui)                      |
| FR-22               | USULAN_EVENT (`proposal_path`), bucket `proposal`                     |
| FR-23               | USULAN_EVENT, EVENT (kolom biaya dan `sumber_dana`)                   |
| FR-08, FR-25        | NOTIFIKASI                                                            |
| FR-09, FR-10        | EVENT, PARTISIPASI (jumlah terdaftar)                                 |
| FR-11               | PARTISIPASI                                                           |
| FR-12               | Tidak butuh tabel (pengingat dijadwalkan di perangkat)                |
| FR-13               | DOKUMENTASI, bucket `dokumentasi`                                     |
| FR-14               | EVENT (`estimasi_sampah_kg`)                                          |
| FR-16               | DOKUMENTASI, EVENT                                                    |
| FR-17               | PROFILES                                                              |
| FR-26               | Belum ada. Menambah kolom realisasi biaya di EVENT saat dikerjakan    |

---

## 5. Riwayat Perubahan Struktur

**Versi 1 (awal):** peran Pengurus dan Anggota, tabel usulan, kode pengurus, status event dihitung otomatis, dokumentasi satu baris per foto.

**Versi 2 (masukan dosen):**

| Perubahan                                                         | Alasan                                                                                        |
| ----------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| USULAN_EVENT: tambah `proposal_path`, `proposal_nama_file`        | Usulan wajib disertai proposal PDF (FR-22)                                                    |
| USULAN_EVENT dan EVENT: tambah tiga kolom biaya dan `sumber_dana` | Rencana biaya dan sumber dana (FR-23)                                                         |
| USULAN_EVENT: tambah `catatan_persetujuan`                        | Catatan Pengurus untuk pengaju pada Formulir Persetujuan (FR-24)                              |
| EVENT: `jam_mulai` dan `jam_selesai` menjadi wajib                | Jam selalu diisi lewat Formulir Persetujuan atau Form Buat Event. Aturan "jam kosong" dicabut |
| Tabel baru NOTIFIKASI                                             | Pusat Notifikasi (FR-08, FR-25)                                                               |
| Fungsi setujui dan tolak usulan                                   | Perubahan status, pembuatan event, dan pembuatan notifikasi dijalankan sebagai satu kesatuan  |
| Bucket baru `proposal` (privat)                                   | File proposal hanya boleh dibuka pengaju dan Pengurus                                         |
| Pengingat H-1 tanpa tabel                                         | Dijadwalkan di perangkat saat RSVP                                                            |

**Versi 3 (peran Admin, saran asisten dosen):**

| Perubahan                                                  | Alasan                                                                                 |
| ---------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| PROFILES: peran `admin` ditambahkan                        | Admin mempromosikan Anggota menjadi Pengurus (FR-28)                                   |
| Tabel KODE_PENGURUS dan fungsi `cek_kode_pengurus` dihapus | Kode dibatalkan: kode bisa bocor dan anggota harus membuat akun baru untuk naik peran  |
| Pemicu `handle_new_user` disederhanakan                    | Semua akun baru Anggota. Tidak ada lagi data peran dari aplikasi                       |
| Tabel baru RIWAYAT_PERAN                                   | Jejak siapa mengubah siapa (FR-29)                                                     |
| Fungsi baru `ubah_peran` dan `daftar_pengguna`             | Promosi dan penurunan peran yang terkontrol, dan daftar pengguna beremail khusus Admin |
| `is_pengurus()` kini mencakup Admin                        | Admin memiliki seluruh hak Pengurus, tanpa mengubah aturan akses satu per satu         |

---

## 6. Keputusan Desain

1. **Event hasil usulan dibuat lewat Formulir Persetujuan.** Jam wajib, kuota boleh kosong (tanpa batas). Aturan lama (kuota dan jam kosong, dilengkapi belakangan) sudah dicabut.
2. **Status event dihitung, bukan disimpan.** Ini menyederhanakan implementasi, tapi berarti tidak ada tombol "Mulai Event" atau "Selesaikan Event".
3. **Foto per peserta.** Setiap peserta bisa mengunggah satu foto sebelum dan satu sesudah. Galeri Dampak (Tahap 2) nantinya menampilkan semua foto dari satu event.
4. **Biaya hanya dicatat.** Tidak ada tabel kas, pembayaran, atau donasi. Rupiah disimpan sebagai bilangan bulat.
5. **Notifikasi dibuat oleh database, bukan oleh aplikasi**, supaya pengguna tidak bisa memalsukan notifikasi dan aplikasi tidak perlu logika tambahan.
6. **Dokumentasi tidak bisa diunggah untuk event yang dibatalkan**, dan hanya setelah event dimulai. Waktu dihitung dengan zona Asia/Jakarta.
