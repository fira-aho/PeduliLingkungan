# ERD dan Struktur Data: Peduli Lingkungan

Dokumen ini disesuaikan dengan **PRD v1.1**: peran Anggota, Pengurus, dan Admin; jabatan panitia per event (Ketua, Sekretaris, Bendahara) beserta tugasnya; alur usulan dengan proposal dan rencana biaya; notifikasi untuk semua peran; serta dokumentasi dampak (foto before-after dan laporan tertulis PDF) yang ditinjau Ketua.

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
    EVENT ||--o{ PANITIA_EVENT : "memiliki"
    PROFILES ||--o{ PANITIA_EVENT : "menjabat"
    EVENT ||--o{ PENGUMUMAN_EVENT : "memiliki"
    PROFILES ||--o{ PENGUMUMAN_EVENT : "menulis"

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
        int realisasi_peralatan
        int realisasi_konsumsi
        int realisasi_lainnya
        text realisasi_catatan
        uuid realisasi_diisi_oleh FK
        timestamp realisasi_diisi_pada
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
        text status
        text alasan_penolakan
        uuid ditinjau_oleh FK
        timestamp ditinjau_pada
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
    PANITIA_EVENT {
        uuid event_id PK
        text jabatan PK
        uuid user_id FK
        uuid ditunjuk_oleh FK
        timestamp dibuat_pada
    }
    PENGUMUMAN_EVENT {
        uuid id PK
        uuid event_id FK
        uuid penulis_id FK
        text judul
        text isi
        timestamp dibuat_pada
    }
```

---

## 2. Kamus Data Tabel

### PROFILES

Data pengguna. Email dan password disimpan oleh sistem autentikasi (bukan di tabel ini).

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) | Sama dengan id akun di sistem autentikasi |
| nama_lengkap | text | Diisi saat registrasi, bisa diubah di Profil |
| role | text | `anggota`, `pengurus`, atau `admin`. Semua akun baru `anggota`. **Tidak boleh diubah langsung oleh pengguna**: hanya lewat fungsi `ubah_peran` (Admin), kecuali Admin pertama yang dibuat manual di dashboard |
| dibuat_pada | timestamp | Waktu akun dibuat |

### RIWAYAT_PERAN

Catatan perubahan peran (FR-29). Diisi otomatis oleh fungsi `ubah_peran`, hanya bisa dibaca Admin.

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| admin_id | uuid (FK, boleh kosong) | Admin yang mengubah. Kosong jika akunnya kelak dihapus |
| user_id | uuid (FK, boleh kosong) | Pengguna yang perannya diubah |
| dari_peran, ke_peran | text | `anggota`, `pengurus`, atau `admin` |
| dibuat_pada | timestamp |  |

### USULAN_EVENT

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| pengaju_id | uuid (FK) | Anggota yang mengajukan |
| judul | text |  |
| lokasi_teks | text | Alamat atau titik kumpul |
| lat, lng | float (boleh kosong) | Koordinat dari "Pilih di peta" |
| tanggal_diusulkan | date |  |
| alasan | text | Alasan atau urgensi |
| proposal_path | text | Lokasi file proposal di bucket penyimpanan privat. **Wajib** |
| proposal_nama_file | text | Nama file asli, untuk ditampilkan di kartu proposal |
| biaya_peralatan, biaya_konsumsi, biaya_lainnya | int | Estimasi dalam rupiah, tidak boleh negatif, default 0. Total dihitung di aplikasi atau tampilan |
| sumber_dana | text | `kas_komunitas`, `sponsor`, `donasi`, atau `swadaya`. Hanya label informasi |
| status | text | `menunggu`, `disetujui`, atau `ditolak` |
| alasan_penolakan | text (boleh kosong) | Wajib diisi jika ditolak |
| catatan_persetujuan | text (boleh kosong) | Catatan Pengurus untuk pengaju saat menyetujui |
| ditinjau_oleh | uuid (FK, boleh kosong) | Pengurus yang memutuskan |
| ditinjau_pada | timestamp (boleh kosong) |  |
| dibuat_pada | timestamp | Dipakai untuk "Diajukan pada" |

Estimasi biaya pada usulan **tidak diubah** saat persetujuan. Versi yang disesuaikan Pengurus disimpan di tabel EVENT, sehingga riwayat estimasi awal tetap ada.

### EVENT

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| dibuat_oleh | uuid (FK) | Harus berperan Pengurus atau Admin |
| usulan_id | uuid (FK, unik, boleh kosong) | Terisi jika event berasal dari usulan yang disetujui |
| judul | text |  |
| deskripsi | text | Untuk event dari usulan, awalnya diisi dari `alasan` |
| lokasi_teks | text |  |
| lat, lng | float (boleh kosong) | Koordinat untuk peta mini dan tombol Google Maps |
| tanggal | date |  |
| jam_mulai, jam_selesai | time | **Wajib** |
| kuota | int (boleh kosong) | Kosong berarti tanpa batas |
| perlengkapan | text (boleh kosong) |  |
| biaya_peralatan, biaya_konsumsi, biaya_lainnya | int | Rencana biaya dalam rupiah, default 0 |
| sumber_dana | text | `kas_komunitas`, `sponsor`, `donasi`, atau `swadaya` |
| dibatalkan | boolean | Default `false`. Hanya status "Dibatalkan" yang disimpan |
| estimasi_sampah_kg | float (boleh kosong) | Diisi Pengurus (FR-14) |
| realisasi_peralatan, realisasi_konsumsi, realisasi_lainnya | int (boleh kosong) | Biaya yang benar-benar keluar, diisi Bendahara lewat `simpan_realisasi_biaya` (FR-33) |
| realisasi_catatan | text (boleh kosong) | Catatan Bendahara |
| realisasi_diisi_oleh, realisasi_diisi_pada | uuid, timestamp (boleh kosong) | Siapa dan kapan terakhir mengisi |
| dibuat_pada, diubah_pada | timestamp |  |

**Status tampil dihitung otomatis, bukan disimpan:**

- `dibatalkan = true` → **Dibatalkan**
- Sekarang sebelum waktu mulai → **Akan Datang**
- Sedang dalam rentang tanggal dan jam → **Berlangsung**
- Sudah lewat → **Selesai**

Event **tidak boleh dibuat dengan insert langsung**. Pembuatannya lewat fungsi `buat_event` atau `setujui_usulan`, yang memaksa tiga jabatan panitia terisi.

### PARTISIPASI

RSVP anggota ke event.

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| event_id | uuid (FK) |  |
| user_id | uuid (FK) |  |
| dibuat_pada | timestamp |  |

Pasangan `event_id` dan `user_id` harus unik, supaya satu orang tidak bisa mendaftar dua kali.

### DOKUMENTASI

Foto before-after dan Laporan Tertulis Kegiatan (PDF). Satu orang punya paling banyak satu foto sebelum, satu foto sesudah, dan satu laporan tertulis PDF per event.

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| event_id | uuid (FK) |  |
| diunggah_oleh | uuid (FK) |  |
| jenis | text | `'sebelum'` (foto sebelum kegiatan), `'sesudah'` (foto sesudah kegiatan), atau `'laporan'` (Laporan Tertulis Kegiatan berformat PDF) — diatur oleh constraint `dokumentasi_jenis_check` pada migrasi `07_laporan_tertulis_dokumentasi.sql` |
| foto_url | text | Lokasi berkas (foto atau PDF laporan tertulis) di bucket privat `dokumentasi` (bukan tautan publik). Untuk menampilkan foto atau membuka/mengunduh PDF, aplikasi membuat tautan sementara (signed URL) |
| status | text | `menunggu`, `disetujui`, atau `ditolak`. **Ditentukan server**, bukan aplikasi |
| alasan_penolakan | text (boleh kosong) | Wajib jika `ditolak` |
| ditinjau_oleh, ditinjau_pada | uuid, timestamp (boleh kosong) | Peninjau dan waktunya |
| dibuat_pada | timestamp |  |

Kombinasi `event_id`, `diunggah_oleh`, dan `jenis` harus unik.

**Aturan status:** item baru dari peserta atau panitia (baik foto `'sebelum'`/`'sesudah'` maupun laporan tertulis `'laporan'`) berstatus `menunggu`. Item milik Ketua event itu, Pengurus, dan Admin langsung `disetujui`. Pengunggah hanya boleh mengganti path berkas (`foto_url`), dan setelah diganti status dihitung ulang oleh pemicu server (kembali `menunggu` untuk peserta/panitia non-Ketua). Kolom status tidak bisa diubah langsung dari aplikasi, hanya lewat fungsi RPC `tinjau_foto` (berlaku untuk seluruh jenis dokumentasi, termasuk `'laporan'`).

### NOTIFIKASI

Notifikasi dalam aplikasi untuk Pusat Notifikasi, berlaku untuk semua peran (FR-08, FR-25, FR-35, FR-36).

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| user_id | uuid (FK) | Penerima notifikasi |
| jenis | text | Lihat daftar di bawah |
| judul | text | Contoh: "Usulanmu disetujui" |
| isi | text | Isi pesan: catatan, alasan, judul pengumuman, tanggal baru, dan sebagainya |
| usulan_id | uuid (FK, boleh kosong) | Tautan ke usulan terkait |
| event_id | uuid (FK, boleh kosong) | Tautan ke event terkait |
| dibaca | boolean | Default `false`. Dasar lencana notifikasi |
| dibuat_pada | timestamp |  |

| Jenis | Penerima | Dibuat oleh |
| --- | --- | --- |
| `usulan_masuk` | Semua Pengurus dan Admin | Pemicu saat usulan dikirim |
| `usulan_disetujui`, `usulan_ditolak` | Pengaju | Fungsi `setujui_usulan`, `tolak_usulan` |
| `ditunjuk_panitia`, `panitia_diganti` | Orang yang bersangkutan | Penetapan panitia |
| `foto_menunggu` | Ketua event | Pemicu saat foto diunggah |
| `foto_disetujui`, `foto_ditolak` | Pengunggah | Fungsi `tinjau_foto` |
| `pengumuman` | Peserta dan panitia event, kecuali penulis | Fungsi `kirim_pengumuman` |
| `event_dibatalkan`, `event_diundur` | Peserta dan panitia event, kecuali yang mengubah | Pemicu saat event diubah |
| `pengingat_h2`, `pengingat_h1` | Peserta dan panitia event | Fungsi `kirim_pengingat` (harian) |

Pengingat unik per orang per event per jenis, sehingga tidak ada notifikasi ganda meskipun fungsinya dijalankan berulang.

### PANITIA_EVENT

Jabatan panitia yang **melekat pada satu event**, bukan peran akun (FR-30, FR-31).

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| event_id | uuid (PK, FK) |  |
| jabatan | text (PK) | `ketua`, `sekretaris`, atau `bendahara` |
| user_id | uuid (FK) | Harus berperan Anggota atau Pengurus |
| ditunjuk_oleh | uuid (FK, boleh kosong) | Pengurus atau Admin yang menunjuk |
| dibuat_pada | timestamp |  |

Satu jabatan hanya satu orang per event (kunci utama), dan satu orang hanya satu jabatan per event (pasangan `event_id` dan `user_id` unik). Kewajiban **tiga jabatan terisi** ditegakkan fungsi pembuat dan penetap panitia, bukan batasan tabel.

### PENGUMUMAN_EVENT

Pengumuman dari Sekretaris (FR-34).

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | uuid (PK) |  |
| event_id | uuid (FK) |  |
| penulis_id | uuid (FK, boleh kosong) |  |
| judul, isi | text | Wajib, tidak boleh kosong |
| dibuat_pada | timestamp |  |

### Penyimpanan file (bukan tabel)

| Bucket | Isi | Akses |
| --- | --- | --- |
| `proposal` | File PDF proposal, maksimal 5 MB (`5242880` byte) | **Privat**: hanya pengaju dan Pengurus |
| `dokumentasi` | Foto before-after (`image/jpeg`, `image/png`, `image/webp`) dan Laporan Tertulis (`application/pdf`), maksimal 5 MB (`5242880` byte) | **Privat** (akses baca pengguna login via signed URL). Keterbatasan: berkas yang belum disetujui secara teknis bisa dibuka pengguna login yang mengetahui path lokasinya. Yang disembunyikan adalah daftarnya melalui RLS tabel `DOKUMENTASI` |

---

## 3. Aturan Akses per Peran

Aturan ini menegakkan FR-19 di sisi database, bukan hanya di aplikasi.

| Tabel / Bucket | Anggota | Pengurus | Admin |
| --- | --- | --- | --- |
| PROFILES | Lihat semua nama dan peran. Ubah **hanya nama sendiri**, tidak bisa mengubah `role` | Sama dengan Anggota | Sama dengan Anggota. Peran orang lain hanya diubah lewat fungsi `ubah_peran` |
| USULAN_EVENT | Buat usulan atas namanya sendiri. Lihat **hanya usulan sendiri** | Lihat semua. Tidak membuat usulan. Perubahan status hanya lewat fungsi setujui dan tolak | Sama dengan Pengurus |
| EVENT | Lihat semua | Ubah dan batalkan. Isi estimasi sampah. **Tidak ada insert langsung**: event dibuat lewat fungsi | Sama dengan Pengurus |
| PANITIA_EVENT | Lihat semua. Tidak bisa mengubah | Sama dengan Anggota. Penetapan hanya lewat fungsi | Sama dengan Pengurus |
| PENGUMUMAN_EVENT | Lihat semua. Penulisan hanya lewat fungsi | Sama dengan Anggota | Sama dengan Anggota |
| PARTISIPASI | Daftar atas namanya sendiri, hanya jika event belum dibatalkan, belum selesai, dan kuota belum penuh. Lihat daftar peserta | Sama dengan Anggota | Sama dengan Anggota |
| DOKUMENTASI | Unggah foto atau laporan PDF atas namanya sendiri jika sudah terdaftar atau panitia event itu, event sudah dimulai dan tidak dibatalkan. Lihat item **disetujui** dan unggahannya sendiri. Hanya boleh mengganti path berkas (`foto_url`). Ketua event juga melihat item yang menunggu | Unggah. Lihat semua item dokumentasi (foto & laporan PDF) | Sama dengan Pengurus |
| NOTIFIKASI | Baca dan tandai dibaca **hanya milik sendiri**. Tidak bisa membuat notifikasi dari aplikasi | Sama dengan Anggota | Sama dengan Anggota |
| RIWAYAT_PERAN | Tidak ada akses | Tidak ada akses | Hanya baca. Diisi oleh fungsi `ubah_peran` |
| Bucket `proposal` | Unggah ke folder miliknya sendiri. Buka hanya file miliknya | Buka semua file | Buka semua file |

Hak **jabatan** (Ketua, Sekretaris, Bendahara) dicek per event di fungsi database, bukan hanya di aplikasi. Pengurus dan Admin selalu menjadi cadangan untuk tugas tiga jabatan itu.

**Registrasi:** aplikasi membuat akun dengan `nama_lengkap` pada data tambahan pendaftaran. Pemicu database `handle_new_user` membuat profil dengan peran `anggota`. Peran, kode, atau apa pun yang dikirim aplikasi untuk menentukan peran **diabaikan**. Peran Pengurus hanya diberikan oleh Admin, dan peran Admin hanya dibuat manual di dashboard database.

**Admin pertama** dibuat dengan perintah SQL manual di dashboard (lihat `supabase/05_admin_menggantikan_kode.sql`). Tidak ada jalan menjadi Admin dari aplikasi, karena fungsi `ubah_peran` hanya menerima peran `anggota` dan `pengurus`.

**Fungsi ubah peran** (satu kesatuan):

1. Memastikan pemanggil berperan Admin, peran baru adalah `anggota` atau `pengurus`, dan pengguna sasaran bukan diri sendiri maupun Admin lain.
2. Memastikan pengguna sasaran ada dan perannya benar-benar berubah.
3. Mengubah `role` pada PROFILES dan menambah satu baris RIWAYAT_PERAN.

**Fungsi daftar pengguna:** hanya untuk Admin. Mengembalikan id, nama, **email**, peran, dan tanggal bergabung. Ini satu-satunya jalan melihat email pengguna lain, sehingga email tidak terbuka untuk semua orang.

**Fungsi setujui usulan** (satu kesatuan, berhasil seluruhnya atau tidak sama sekali):

1. Memastikan pemanggil berperan Pengurus atau Admin dan usulan masih berstatus `menunggu`.
2. Mengubah usulan menjadi `disetujui`, mengisi `ditinjau_oleh`, `ditinjau_pada`, dan `catatan_persetujuan`.
3. Membuat satu baris EVENT dari data Formulir Persetujuan, dengan judul dan lokasi disalin dari usulan serta `usulan_id` terisi.
4. Menetapkan tiga jabatan panitia (wajib, tiga orang berbeda, Anggota atau Pengurus) dan memberi notifikasi penunjukan.
5. Membuat satu baris NOTIFIKASI `usulan_disetujui` untuk pengaju.

**Fungsi tolak usulan** (juga satu kesatuan):

1. Memastikan pemanggil berperan Pengurus atau Admin, usulan berstatus `menunggu`, dan alasan penolakan tidak kosong.
2. Mengubah usulan menjadi `ditolak` beserta `alasan_penolakan`, `ditinjau_oleh`, dan `ditinjau_pada`.
3. Membuat satu baris NOTIFIKASI `usulan_ditolak` berisi alasannya untuk pengaju.

**Fungsi buat event:** hanya Pengurus atau Admin. Membuat event dan menetapkan tiga jabatan panitia sekaligus. Gagal jika ada jabatan kosong, satu orang memegang dua jabatan, atau orang yang ditunjuk bukan Anggota atau Pengurus.

**Fungsi tetapkan panitia:** hanya Pengurus atau Admin. Mengganti ketiga jabatan sekaligus pada event yang sudah ada. Orang baru dan orang yang digantikan diberi notifikasi.

**Fungsi tinjau foto:** hanya Ketua event itu, atau Pengurus dan Admin sebagai cadangan. Hanya untuk item berstatus `menunggu` pada tabel `DOKUMENTASI` — berlaku seragam untuk foto (`'sebelum'`, `'sesudah'`) maupun laporan tertulis PDF (`'laporan'`). Menolak butuh alasan. Pengunggah diberi notifikasi.

**Fungsi simpan realisasi biaya:** hanya Bendahara event itu, atau cadangan. Hanya setelah event dimulai dan tidak dibatalkan. Ketiga jumlah wajib diisi dan tidak negatif.

**Fungsi kirim pengumuman:** hanya Sekretaris event itu, atau cadangan, dan tidak untuk event yang dibatalkan. Menyimpan pengumuman dan memberi notifikasi ke peserta dan panitia.

**Pemicu otomatis:**

- *Usulan dikirim* → notifikasi `usulan_masuk` ke semua Pengurus dan Admin.
- *Event dibatalkan atau tanggal atau jam berubah* → notifikasi ke peserta dan panitia, kecuali yang mengubah.
- *Foto diunggah atau berkasnya diganti* → status ditentukan server, dan Ketua diberi notifikasi jika foto menunggu.

**Fungsi kirim pengingat:** tidak bisa dipanggil dari aplikasi. Dijalankan penjadwal harian (pukul 08.00 WIB) atau manual dari dashboard saat demo. Membuat notifikasi H-2 dan H-1 untuk peserta dan panitia event yang tidak dibatalkan.

### Kontrak Fungsi untuk Aplikasi

Dipanggil dari Flutter dengan `supabase.rpc('nama_fungsi', params: {...})`.

| Fungsi | Parameter | Hasil | Siapa yang boleh |
| --- | --- | --- | --- |
| `buat_event` | `p_judul`, `p_deskripsi`, `p_lokasi_teks`, `p_lat`, `p_lng`, `p_tanggal`, `p_jam_mulai`, `p_jam_selesai`, `p_kuota`, `p_perlengkapan`, `p_biaya_peralatan`, `p_biaya_konsumsi`, `p_biaya_lainnya`, `p_sumber_dana`, `p_ketua`, `p_sekretaris`, `p_bendahara` (tiga terakhir uuid wajib) | id event | Pengurus, Admin |
| `tetapkan_panitia` | `p_event_id`, `p_ketua`, `p_sekretaris`, `p_bendahara` | tidak ada | Pengurus, Admin |
| `setujui_usulan` | `p_usulan_id`, `p_tanggal`, `p_jam_mulai`, `p_jam_selesai`, `p_kuota` (boleh kosong), `p_perlengkapan`, `p_biaya_peralatan`, `p_biaya_konsumsi`, `p_biaya_lainnya`, `p_sumber_dana`, `p_catatan`, `p_ketua`, `p_sekretaris`, `p_bendahara` | id event yang terbit | Pengurus, Admin |
| `tolak_usulan` | `p_usulan_id` (uuid), `p_alasan` (text) | tidak ada | Pengurus, Admin |
| `tinjau_foto` | `p_dokumentasi_id`, `p_setuju` (boolean), `p_alasan` (wajib jika menolak) | tidak ada | Ketua event itu, Pengurus, Admin (berlaku untuk seluruh `jenis` pada `public.dokumentasi`, termasuk `'laporan'`) |
| `simpan_realisasi_biaya` | `p_event_id`, `p_peralatan`, `p_konsumsi`, `p_lainnya`, `p_catatan` (boleh kosong) | tidak ada | Bendahara event itu, Pengurus, Admin |
| `kirim_pengumuman` | `p_event_id`, `p_judul`, `p_isi` | id pengumuman | Sekretaris event itu, Pengurus, Admin |
| `is_panitia` | `p_event_id`, `p_jabatan` (boleh kosong) | benar atau salah | Pengguna login (untuk menampilkan kartu Tugas Saya) |
| `daftar_pengguna` | tidak ada | daftar: `id`, `nama_lengkap`, `email`, `role`, `dibuat_pada` (terbaru dulu) | Admin |
| `ubah_peran` | `p_user_id` (uuid), `p_peran_baru` (`'anggota'` atau `'pengurus'`) | tidak ada | Admin |

Semua fungsi melempar pesan error berbahasa Indonesia, misalnya jika pemanggil tidak berhak, usulan sudah diputuskan, alasan kosong, jabatan panitia tidak lengkap atau ganda, atau (untuk `ubah_peran`) sasarannya diri sendiri atau sesama Admin. Aplikasi perlu menangkap error itu dan menampilkannya.

**Perubahan yang memengaruhi kode aplikasi:** event tidak lagi dibuat dengan insert langsung ke tabel `event` (gunakan `buat_event`), dan `setujui_usulan` kini memerlukan tiga parameter panitia. Untuk menampilkan panitia, baca tabel `panitia_event`. Untuk pemilih panitia, baca tabel `profiles` (nama dan peran) dan saring peran `anggota` dan `pengurus`. Untuk mengetahui apakah pengguna memegang jabatan di sebuah event, baca `panitia_event` miliknya.

### Konvensi Penyimpanan File

| Bucket | Pola lokasi file | Batas & MIME Diizinkan |
| --- | --- | --- |
| `proposal` | `<id-pengguna>/<nama-file>.pdf` | PDF (`application/pdf`), maksimal 5 MB (`5242880` byte) |
| `dokumentasi` | `{event_id}/{user_id}/{nama_file}` (di aplikasi: `<event_id>/<user_id>/<jenis>_<timestamp>.<ekstensi>`) | Gambar (`image/jpeg`, `image/png`, `image/webp`) dan Laporan Tertulis (`application/pdf`), maksimal 5 MB (`5242880` byte) |

Karena kedua bucket privat, file ditampilkan lewat tautan sementara (signed URL), dan kolom `proposal_path` serta `foto_url` menyimpan **lokasi file di bucket**, bukan alamat yang bisa dibuka langsung. Pola lokasi di atas wajib diikuti, karena aturan akses file membaca id pengguna dari lokasi tersebut.

---

## 4. Pemetaan Functional Requirement ke Tabel

| FR | Tabel dan fungsi yang terlibat |
| --- | --- |
| FR-01, FR-02, FR-20 | PROFILES (+ sistem autentikasi) |
| FR-18, FR-21, FR-26 | Dihapus (digantikan FR-27, FR-28, FR-33) |
| FR-27 | PROFILES (+ sistem autentikasi untuk email), fungsi `daftar_pengguna` |
| FR-28, FR-29 | PROFILES, RIWAYAT_PERAN, fungsi `ubah_peran` |
| FR-19 | Aturan akses (bagian 3) |
| FR-03 | EVENT, PANITIA_EVENT, fungsi `buat_event` |
| FR-15, FR-31 | EVENT, PANITIA_EVENT, fungsi `tetapkan_panitia`, pemicu perubahan event |
| FR-04, FR-07 | USULAN_EVENT |
| FR-05, FR-06 | USULAN_EVENT, NOTIFIKASI (fungsi tolak) |
| FR-24 | USULAN_EVENT, EVENT, PANITIA_EVENT, NOTIFIKASI (fungsi setujui) |
| FR-22 | USULAN_EVENT (`proposal_path`), bucket `proposal` |
| FR-23 | USULAN_EVENT, EVENT (kolom biaya dan `sumber_dana`) |
| FR-30 | PANITIA_EVENT, fungsi `buat_event`, `setujui_usulan`, `tetapkan_panitia` |
| FR-08, FR-25 | NOTIFIKASI |
| FR-35, FR-36 | NOTIFIKASI, pemicu pada EVENT dan USULAN_EVENT |
| FR-09, FR-10 | EVENT, PARTISIPASI, PANITIA_EVENT, PENGUMUMAN_EVENT |
| FR-11 | PARTISIPASI |
| FR-12 | NOTIFIKASI, fungsi `kirim_pengingat` (+ penjadwal harian) |
| FR-13, FR-32 | DOKUMENTASI, bucket `dokumentasi`, fungsi `tinjau_foto` |
| FR-14 | EVENT (`estimasi_sampah_kg`) |
| FR-16 | DOKUMENTASI (hanya `disetujui`), EVENT |
| FR-17 | PROFILES |
| FR-33 | EVENT (kolom `realisasi_*`), fungsi `simpan_realisasi_biaya` |
| FR-34 | PENGUMUMAN_EVENT, NOTIFIKASI, fungsi `kirim_pengumuman` |
| FR-37 | EVENT (`lat`, `lng`), PANITIA_EVENT |
| FR-38 | Sistem autentikasi (tidak butuh tabel) |

---

## 5. Riwayat Perubahan Struktur

**Versi 1 (awal):** peran Pengurus dan Anggota, tabel usulan, kode pengurus, status event dihitung otomatis, dokumentasi satu baris per foto.

**Versi 2 (masukan dosen):**

| Perubahan | Alasan |
| --- | --- |
| USULAN_EVENT: tambah `proposal_path`, `proposal_nama_file` | Usulan wajib disertai proposal PDF (FR-22) |
| USULAN_EVENT dan EVENT: tambah tiga kolom biaya dan `sumber_dana` | Rencana biaya dan sumber dana (FR-23) |
| USULAN_EVENT: tambah `catatan_persetujuan` | Catatan Pengurus untuk pengaju pada Formulir Persetujuan (FR-24) |
| EVENT: `jam_mulai` dan `jam_selesai` menjadi wajib | Jam selalu diisi lewat Formulir Persetujuan atau Form Buat Event. Aturan "jam kosong" dicabut |
| Tabel baru NOTIFIKASI | Pusat Notifikasi (FR-08, FR-25) |
| Fungsi setujui dan tolak usulan | Perubahan status, pembuatan event, dan pembuatan notifikasi dijalankan sebagai satu kesatuan |
| Bucket baru `proposal` (privat) | File proposal hanya boleh dibuka pengaju dan Pengurus |
| Pengingat H-1 tanpa tabel | Dijadwalkan di perangkat saat RSVP |

**Versi 3 (peran Admin, saran asisten dosen):**

| Perubahan | Alasan |
| --- | --- |
| PROFILES: peran `admin` ditambahkan | Admin mempromosikan Anggota menjadi Pengurus (FR-28) |
| Tabel KODE_PENGURUS dan fungsi `cek_kode_pengurus` dihapus | Kode dibatalkan: kode bisa bocor dan anggota harus membuat akun baru untuk naik peran |
| Pemicu `handle_new_user` disederhanakan | Semua akun baru Anggota. Tidak ada lagi data peran dari aplikasi |
| Tabel baru RIWAYAT_PERAN | Jejak siapa mengubah siapa (FR-29) |
| Fungsi baru `ubah_peran` dan `daftar_pengguna` | Promosi dan penurunan peran yang terkontrol, dan daftar pengguna beremail khusus Admin |
| `is_pengurus()` kini mencakup Admin | Admin memiliki seluruh hak Pengurus, tanpa mengubah aturan akses satu per satu |

**Versi 4 (review dosen: panitia, notifikasi, dan tugas jabatan):**

| Perubahan | Alasan |
| --- | --- |
| Tabel baru PANITIA_EVENT | Jabatan Ketua, Sekretaris, Bendahara melekat pada event dan wajib terisi (FR-30) |
| Tabel baru PENGUMUMAN_EVENT | Tugas Sekretaris (FR-34) |
| EVENT: kolom `realisasi_*` | Tugas Bendahara menggantikan FR-26 (FR-33) |
| DOKUMENTASI: kolom status, alasan penolakan, peninjau | Persetujuan foto oleh Ketua (FR-32) |
| NOTIFIKASI: jenis diperluas menjadi 13 jenis | Notifikasi untuk semua peran dan semua kejadian (FR-35, FR-36, dan lainnya) |
| Insert langsung ke EVENT dicabut, diganti fungsi `buat_event` | Agar tiga jabatan panitia selalu terisi |
| `setujui_usulan` berganti tanda tangan | Menyertakan panitia |
| Fungsi baru: `tetapkan_panitia`, `tinjau_foto`, `simpan_realisasi_biaya`, `kirim_pengumuman`, `kirim_pengingat`, `is_panitia` | Tugas jabatan dan pengingat |
| Pemicu baru: usulan masuk, perubahan event, status foto | Notifikasi otomatis dan status foto ditentukan server |
| Pengingat dipindah dari perangkat ke server (H-2 dan H-1) | Bisa didemokan di Chrome dan tampil di Pusat Notifikasi |

**Versi 5 (revisi hasil demo dosen — migrasi `supabase/07_laporan_tertulis_dokumentasi.sql`):**

| Perubahan | Alasan |
| --- | --- |
| `public.dokumentasi`: `dokumentasi_jenis_check` diperluas ke `'sebelum'`, `'sesudah'`, `'laporan'` | Mendukung unggah dan verifikasi **Laporan Tertulis Kegiatan (PDF)** di samping foto before-after (FR-13, FR-32) |
| Storage bucket `dokumentasi`: `allowed_mime_types` diperluas dengan `'application/pdf'` (tetap maks 5 MB / `5242880` byte) | Memungkinkan penyimpanan laporan tertulis PDF di bucket privat `dokumentasi` dengan pola `{event_id}/{user_id}/{nama_file}` |
| Kontrak RPC `tinjau_foto` dipertahankan tanpa perubahan tanda tangan | Berlaku seragam untuk seluruh jenis baris di `public.dokumentasi`, termasuk item `'laporan'` |

### Daftar Skrip Migrasi Database (`supabase/`)

1. `01_tabel.sql` — skema tabel awal dan indeks
2. `02_fungsi.sql` — fungsi dan pemicu persetujuan/penolakan usulan
3. `03_aturan_akses.sql` — kebijakan Row Level Security (RLS) per peran
4. `04_storage_dan_data_awal.sql` — bucket privat `proposal` & `dokumentasi` beserta kebijakan storage
5. `05_admin_menggantikan_kode.sql` — peran Admin, `ubah_peran`, `daftar_pengguna`, dan `riwayat_peran`
6. `06_panitia_notifikasi_tugas.sql` — tabel `panitia_event` & `pengumuman_event`, `buat_event`, `tetapkan_panitia`, `tinjau_foto`, `simpan_realisasi_biaya`, `kirim_pengumuman`, notifikasi 13 jenis, dan pengingat H-2/H-1
7. `07_laporan_tertulis_dokumentasi.sql` — perluasan constraint `dokumentasi_jenis_check` (`'sebelum'`, `'sesudah'`, `'laporan'`) dan penambahan `'application/pdf'` pada `allowed_mime_types` bucket `dokumentasi`

---

## 6. Keputusan Desain

1. **Event hasil usulan dibuat lewat Formulir Persetujuan.** Jam wajib, kuota boleh kosong (tanpa batas). Aturan lama (kuota dan jam kosong, dilengkapi belakangan) sudah dicabut.
2. **Status event dihitung, bukan disimpan.** Ini menyederhanakan implementasi, tapi berarti tidak ada tombol "Mulai Event" atau "Selesaikan Event".
3. **Dokumentasi per peserta/panitia.** Setiap peserta terdaftar atau panitia event bisa mengunggah paling banyak satu foto sebelum, satu foto sesudah, dan satu laporan tertulis (PDF) per event. Detail Event dan Galeri Dampak menampilkan item dokumentasi yang sudah berstatus `disetujui`.
4. **Biaya hanya dicatat.** Tidak ada tabel kas, pembayaran, atau donasi. Rupiah disimpan sebagai bilangan bulat.
5. **Notifikasi dibuat oleh database, bukan oleh aplikasi**, supaya pengguna tidak bisa memalsukan notifikasi dan aplikasi tidak perlu logika tambahan.
6. **Dokumentasi tidak bisa diunggah untuk event yang dibatalkan**, dan hanya setelah event dimulai. Waktu dihitung dengan zona Asia/Jakarta.
7. **Jabatan melekat pada event, bukan peran akun.** Hak jabatan hanya berlaku di event itu dan tidak berhenti saat event selesai, karena persetujuan foto dan realisasi biaya sering dikerjakan setelah acara.
8. **Cadangan Pengurus dan Admin** untuk ketiga tugas jabatan, supaya event tidak macet jika pemegang jabatan tidak aktif.
9. **Status foto ditentukan server.** Foto Ketua, Pengurus, dan Admin langsung disetujui, dan penggantian berkas menghitung ulang status.
10. **Pengingat dibuat di server, bukan di perangkat.** Tersedia penjadwal harian (jika ekstensi penjadwalan aktif) dan perintah manual untuk demo. Notifikasi tetap hanya terlihat saat aplikasi dibuka, bukan push.
11. **Admin tidak bisa ditunjuk sebagai panitia**, untuk menjaga pemisahan tugas: Admin mengelola peran, bukan menjalankan event.