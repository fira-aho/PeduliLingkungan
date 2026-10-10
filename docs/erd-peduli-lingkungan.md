# ERD dan Struktur Data: Peduli Lingkungan

Dokumen ini menggantikan ERD lama di blueprint. Disesuaikan dengan **PRD v0.4**: peran Pengurus dan Anggota, alur usulan event, kode pengurus, dan dokumentasi dampak.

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
    EVENT ||--o{ PARTISIPASI : "memiliki"
    EVENT ||--o{ DOKUMENTASI : "memiliki"
    USULAN_EVENT |o--o| EVENT : "menjadi"
    KODE_PENGURUS }o--o| PROFILES : "dipakai_oleh"

    PROFILES {
        uuid id PK
        text nama_lengkap
        text role
        timestamp dibuat_pada
    }
    KODE_PENGURUS {
        uuid id PK
        text kode
        boolean sekali_pakai
        text status
        uuid dipakai_oleh FK
        timestamp dipakai_pada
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
        text status
        text alasan_penolakan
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
```

---

## 2. Kamus Data Tabel

### PROFILES
Data pengguna. Email dan password disimpan oleh sistem autentikasi (bukan di tabel ini).

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | Sama dengan id akun di sistem autentikasi |
| nama_lengkap | text | Diisi saat registrasi, bisa diubah di Profil |
| role | text | `anggota` atau `pengurus`. **Tidak boleh diubah langsung oleh pengguna** |
| dibuat_pada | timestamp | Waktu akun dibuat |

### KODE_PENGURUS
Mendukung FR-18 (kode tetap) dan FR-21 (kode sekali pakai) dengan tabel yang sama.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | |
| kode | text (unik) | Kode yang dimasukkan saat registrasi |
| sekali_pakai | boolean | `false` = kode tetap (Tahap Awal, bisa dipakai berulang). `true` = kode sekali pakai (Pengembangan Lanjutan) |
| status | text | `belum_dipakai` atau `sudah_dipakai`. Hanya berubah jika `sekali_pakai = true` |
| dipakai_oleh | uuid (FK, boleh kosong) | Akun yang memakai kode |
| dipakai_pada | timestamp | Waktu pemakaian |
| dibuat_pada | timestamp | |

Peralihan dari kode tetap ke kode sekali pakai cukup dengan menambah baris baru berstatus `sekali_pakai = true` dan menonaktifkan kode tetap. Strukturnya tidak perlu diubah.

### USULAN_EVENT

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | |
| pengaju_id | uuid (FK) | Anggota yang mengajukan |
| judul | text | |
| lokasi_teks | text | Alamat atau titik kumpul |
| lat, lng | float (boleh kosong) | Koordinat dari "Pilih di peta" |
| tanggal_diusulkan | date | |
| alasan | text | Alasan atau urgensi |
| status | text | `menunggu`, `disetujui`, atau `ditolak` |
| alasan_penolakan | text (boleh kosong) | Wajib diisi jika ditolak |
| ditinjau_oleh | uuid (FK, boleh kosong) | Pengurus yang memutuskan |
| ditinjau_pada | timestamp (boleh kosong) | |
| dibuat_pada | timestamp | Dipakai untuk "Diajukan pada" |

### EVENT

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | |
| dibuat_oleh | uuid (FK) | Harus berperan Pengurus |
| usulan_id | uuid (FK, unik, boleh kosong) | Terisi jika event berasal dari usulan yang disetujui |
| judul | text | |
| deskripsi | text | |
| lokasi_teks | text | |
| lat, lng | float (boleh kosong) | |
| tanggal | date | |
| jam_mulai, jam_selesai | time (boleh kosong) | Kosong untuk event dari usulan, sampai Pengurus melengkapi lewat Edit Event |
| kuota | int (boleh kosong) | Kosong berarti tanpa batas |
| perlengkapan | text (boleh kosong) | |
| dibatalkan | boolean | Default `false`. Hanya status "Dibatalkan" yang disimpan |
| estimasi_sampah_kg | float (boleh kosong) | Diisi Pengurus (FR-14) |
| dibuat_pada, diubah_pada | timestamp | |

**Status tampil dihitung otomatis, bukan disimpan:**
- `dibatalkan = true` → **Dibatalkan**
- Sekarang sebelum waktu mulai → **Akan Datang**
- Sedang dalam rentang tanggal dan jam → **Berlangsung** (jika jam kosong, berlangsung sepanjang tanggal itu)
- Sudah lewat → **Selesai**

Dengan begitu tidak perlu tombol atau penjadwal untuk mengubah status.

### PARTISIPASI
RSVP anggota ke event.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | |
| event_id | uuid (FK) | |
| user_id | uuid (FK) | |
| dibuat_pada | timestamp | |

Pasangan `event_id` dan `user_id` harus unik, supaya satu orang tidak bisa mendaftar dua kali.

### DOKUMENTASI
Foto before-after. Satu orang punya paling banyak satu foto sebelum dan satu foto sesudah per event.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid (PK) | |
| event_id | uuid (FK) | |
| diunggah_oleh | uuid (FK) | |
| jenis | text | `sebelum` atau `sesudah` |
| foto_url | text | Alamat file di penyimpanan |
| dibuat_pada | timestamp | |

Kombinasi `event_id`, `diunggah_oleh`, dan `jenis` harus unik.

---

## 3. Aturan Akses per Peran

Aturan ini menegakkan FR-19 di sisi database, bukan hanya di aplikasi.

| Tabel | Anggota | Pengurus |
|---|---|---|
| PROFILES | Lihat semua nama. Ubah **hanya nama sendiri**, tidak bisa mengubah `role` | Sama dengan Anggota |
| KODE_PENGURUS | Tidak ada akses langsung. Pengecekan lewat fungsi saat registrasi | Tidak ada akses langsung |
| USULAN_EVENT | Buat usulan atas namanya sendiri. Lihat **hanya usulan sendiri** | Lihat semua. Ubah status (setujui atau tolak) |
| EVENT | Lihat semua | Buat, ubah, dan batalkan. Isi estimasi sampah |
| PARTISIPASI | Daftar atas namanya sendiri, hanya jika event belum dibatalkan, belum selesai, dan kuota belum penuh. Lihat daftar peserta | Sama dengan Anggota |
| DOKUMENTASI | Unggah atas namanya sendiri, hanya jika sudah terdaftar di event itu dan event berstatus Berlangsung atau Selesai. Lihat semua | Unggah dan lihat semua |

**Pengecekan Kode Pengurus saat registrasi** dilakukan oleh fungsi di sisi server: jika kode valid, akun dibuat dengan `role = pengurus`; jika kosong, `role = anggota`; jika salah, registrasi ditolak dengan pesan error. Peran tidak boleh ditentukan oleh aplikasi.

**Alur setujui usulan:** saat Pengurus menyetujui, sistem mengubah status usulan menjadi `disetujui` dan membuat satu baris EVENT baru yang menyalin judul, lokasi, dan tanggal dari usulan, mengisi `deskripsi` dari `alasan`, serta mengisi `usulan_id`.

---

## 4. Pemetaan Functional Requirement ke Tabel

| FR | Tabel yang terlibat |
|---|---|
| FR-01, FR-02, FR-20 | PROFILES (+ sistem autentikasi) |
| FR-18, FR-21 | KODE_PENGURUS, PROFILES |
| FR-19 | Aturan akses (bagian 3) |
| FR-03, FR-15 | EVENT |
| FR-04, FR-07 | USULAN_EVENT |
| FR-05, FR-06 | USULAN_EVENT, EVENT |
| FR-09, FR-10 | EVENT, PARTISIPASI (jumlah terdaftar) |
| FR-11 | PARTISIPASI |
| FR-13 | DOKUMENTASI |
| FR-14 | EVENT (`estimasi_sampah_kg`) |
| FR-16 | DOKUMENTASI, EVENT |
| FR-17 | PROFILES |
| FR-08, FR-12 | Belum butuh tabel di MVP. Tahap lanjutan bisa menambah tabel NOTIFIKASI |

---

## 5. Perubahan dari ERD Lama

| ERD lama | ERD baru | Alasan |
|---|---|---|
| USER tanpa peran | PROFILES dengan `role` | Sistem Pengurus dan Anggota |
| Tidak ada tabel usulan | USULAN_EVENT | Alur pengajuan dan persetujuan |
| Tidak ada kode pengurus | KODE_PENGURUS | FR-18 dan FR-21 |
| PARTISIPASI punya `status_kehadiran` | Dihapus | PRD hanya mencakup RSVP, tidak ada check-in kehadiran |
| EVENT punya `status` tersimpan | `dibatalkan` + status tampil dihitung | Tidak perlu penjadwal untuk mengubah status |
| DOKUMENTASI satu baris berisi foto sebelum dan sesudah | Satu baris per foto dengan `jenis` | Tiap peserta mengunggah fotonya sendiri |
| GRUP dan relasinya | Dihapus | Fitur Grup ada di Tahap 3, di luar scope |
| LAPORAN_TITIK | Dihapus | Peta Titik Rawan ada di Tahap 3, di luar scope |

---

## 6. Keputusan Desain

1. **Usulan tidak punya kuota dan jam (DIPUTUSKAN: opsi A).** Form usulan hanya berisi judul, lokasi, tanggal, dan alasan. Event hasil persetujuan dibuat dengan `kuota` dan jam **kosong** (tanpa batas), lalu Pengurus melengkapinya lewat Edit Event. Konsekuensinya, di Detail Event, baris kuota menampilkan "[Terdaftar] peserta" saat kuota kosong, dan baris waktu hanya menampilkan tanggal saat jam kosong. Layar Detail Usulan tidak berubah.
2. **Status event dihitung, bukan disimpan.** Ini menyederhanakan implementasi, tapi berarti tidak ada tombol "Mulai Event" atau "Selesaikan Event".
3. **Foto per peserta.** Setiap peserta bisa mengunggah satu foto sebelum dan satu sesudah. Galeri Dampak (Tahap 2) nantinya menampilkan semua foto dari satu event.
