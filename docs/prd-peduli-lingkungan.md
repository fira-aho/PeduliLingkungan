# PRD (Product Requirements Document)
## Peduli Lingkungan

---

## Metadata Dokumen

| Field | Keterangan |
|---|---|
| **Judul Produk/Fitur** | Peduli Lingkungan — Aplikasi Komunitas Aksi Bersih-Bersih Lingkungan |
| **Tim Inti (Stakeholders)** | *(belum ada pembagian peran; dikerjakan bersama)* |
| **Anggota Kelompok** | Andika Ferdianto, Mahsyuri Yudistira, Raffa Nugraha, Rafi Adriyan Ramadhan, Kevin |
| **Status Dokumen** | Draft |
| **Target Rilis** | *(belum ditentukan)* |

### Riwayat Perubahan (Change Log)

| Tanggal | Versi | Pengubah | Perubahan |
|---|---|---|---|
| 2026-10-07 | 0.1 | *(nama anggota)* | Pembuatan draf awal PRD — latar belakang, tujuan, persona, ruang lingkup, dan fitur inti |
| 2026-10-07 | 0.2 | Kelompok | Menambahkan tabel Functional Requirements (FR-01 s/d FR-17) dan menetapkan susunan Tim Inti |
| 2026-10-08 | 0.3 | Kelompok | Revisi alur registrasi (semua pendaftar otomatis Anggota, Pengurus via kode undangan); revisi FR-01; menambah FR-18 s/d FR-20; menambah bagian Aturan Peran & Registrasi serta Daftar UI lengkap (MVP, Tahap Lanjutan, dan Pengembangan Masa Depan) |
| 2026-10-08 | 0.4 | Kelompok | Memperjelas implementasi Kode Pengurus: Tahap Awal memakai kode tetap (agar cepat selesai), dengan rencana pengembangan ke kode sekali pakai berbasis database; revisi FR-18, menambah FR-21, dan merevisi Aturan Registrasi |
| 2026-10-09 | 0.5 | Kelompok | Menetapkan aturan event hasil usulan (kuota dan jam kosong, dilengkapi Pengurus lewat Edit Event) dan status event yang dihitung otomatis; disesuaikan dengan ERD baru |
| 2026-10-09 | 0.6 | Kelompok | Menghapus pembagian peran tim dari metadata (dikerjakan bersama); mengonfirmasi Supabase sebagai backend; pembagian paket kerja dipindahkan ke dokumen rencana pengembangan |

---

## 1. Latar Belakang

Ajakan bersih-bersih lingkungan saat ini umumnya hanya disebarkan lewat media sosial pribadi (story WhatsApp/Instagram) yang sifatnya sementara dan mudah tenggelam oleh unggahan lain. Akibatnya, informasi event bersih-bersih sulit ditemukan kembali, sulit dilacak kepastiannya, dan tidak ada tempat terpusat bagi orang yang ingin berkontribusi untuk mencari kegiatan semacam ini.

Selain itu, belum ada mekanisme yang memastikan kelayakan sebuah event — siapa saja berpotensi mengklaim mengadakan kegiatan tanpa ada pihak yang memvalidasi kejelasan lokasi, waktu, maupun tujuannya. Dampak dari aksi bersih-bersih yang sudah dilakukan pun jarang terdokumentasi dengan baik, sehingga sulit menunjukkan hasil nyata dari kegiatan tersebut (tidak ada bukti before-after, tidak ada data jumlah sampah yang berhasil dikumpulkan).

**Masalah yang diselesaikan:**
- Ajakan bersih-bersih lingkungan tersebar tidak terkoordinasi dan sulit dilacak
- Tidak ada mekanisme validasi kelayakan sebuah event sebelum dipublikasikan
- Dampak aksi bersih-bersih jarang terdokumentasi secara jelas dan terukur
- Relawan kesulitan menemukan event bersih-bersih tepercaya di daerah tertentu

---

## 2. Tujuan

Produk ini dibuat untuk:

1. Menyediakan wadah terpusat bagi pengurus untuk membuat dan mengelola event bersih-bersih lingkungan secara terstruktur
2. Memberikan jalur partisipasi bagi anggota melalui pengajuan usulan event, sehingga ide kegiatan tidak terbatas hanya pada pengurus
3. Menjaga kualitas dan keabsahan event melalui proses tinjauan/persetujuan oleh pengurus sebelum event dipublikasikan
4. Mempermudah anggota menemukan dan bergabung ke event bersih-bersih terdekat
5. Mendokumentasikan dampak nyata dari setiap event (foto before-after, estimasi jumlah sampah terkumpul)

---

## 3. Persona Pengguna & Skenario

### Persona 1 — Pengurus
**Nama (contoh):** Dimas, 24 tahun, koordinator komunitas lingkungan lokal
**Kebutuhan:** Mengelola kegiatan bersih-bersih secara terorganisir, memastikan setiap event yang terbit jelas dan layak dijalankan.

**Skenario:**
Dimas menerima banyak usulan lokasi kotor dari anggota komunitasnya lewat aplikasi. Ia membuka halaman Review Usulan, memeriksa detail lokasi dan alasan yang diajukan, lalu menyetujui salah satu usulan yang dianggap paling mendesak. Event tersebut otomatis terbit dan bisa diikuti anggota lain. Di waktu lain, Dimas juga langsung membuat event sendiri untuk kegiatan rutin bulanan komunitasnya tanpa perlu melalui proses pengajuan.

### Persona 2 — Anggota
**Nama (contoh):** Sari, 20 tahun, mahasiswa yang peduli isu lingkungan
**Kebutuhan:** Mencari kegiatan bersih-bersih yang bisa diikuti, dan menyalurkan ide lokasi yang menurutnya perlu dibersihkan.

**Skenario:**
Sari melihat tumpukan sampah di sekitar taman dekat kosnya. Ia membuka aplikasi, mengisi form usulan event dengan lokasi dan alasan, lalu mengirimkannya ke pengurus. Beberapa hari kemudian ia mendapat notifikasi bahwa usulannya disetujui. Sari pun mendaftar (RSVP) untuk ikut event tersebut, hadir pada hari pelaksanaan, dan mengunggah foto before-after sebagai dokumentasi kontribusinya.

---

## 4. Ruang Lingkup Proyek

### In Scope (Termasuk dalam pengembangan saat ini)
- Sistem autentikasi dengan dua peran: Pengurus dan Anggota (pendaftaran terbuka; semua pendaftar otomatis menjadi Anggota, akses Pengurus melalui kode undangan)
- Pengurus dapat membuat event secara langsung
- Anggota dapat mengajukan usulan event untuk ditinjau pengurus
- Pengurus dapat menyetujui/menolak usulan event
- Anggota dapat mencari, melihat detail, dan mendaftar (RSVP) ke event
- Dokumentasi dampak event (upload foto before-after, estimasi jumlah sampah)

### Out of Scope (Belum termasuk dalam tahap ini)
- Fitur Grup/Komunitas (pembentukan grup resmi, keanggotaan grup)
- Peta titik rawan sampah (pelaporan lokasi kotor secara crowdsourced di luar alur pengajuan event)
- Sistem badge/riwayat kontribusi personal
- Fitur sosial tambahan (komentar, chat antar pengguna, dsb.)
- Integrasi pembayaran atau donasi
- Seleksi/persetujuan/tes untuk pendaftaran Anggota (pendaftaran dibuat terbuka)
- Pembuatan akun Pengurus lewat pengajuan dalam aplikasi (Pengurus ditunjuk, bukan mendaftar sendiri)
- Kode Pengurus sekali pakai berbasis database (FR-21): direncanakan sebagai pengembangan lanjutan, menggantikan kode tetap yang dipakai di tahap awal

---

## 5. Fitur Inti yang Wajib Ada (MVP)

1. **Login/Register** — pendaftaran terbuka, semua pendaftar otomatis menjadi Anggota; akses Pengurus melalui kode undangan
2. **Buat Event (Pengurus)** — pengurus membuat event: judul, lokasi, tanggal, kuota
3. **Ajukan Event (Anggota)** — anggota mengirim usulan event ke pengurus untuk ditinjau
4. **Review Usulan (Pengurus)** — pengurus menyetujui/menolak usulan yang masuk
5. **Cari & Ikut Event** — anggota melihat daftar event dan mendaftar (RSVP)
6. **Dokumentasi Dampak** — upload foto before-after + estimasi jumlah sampah setelah event selesai

---

## 6. Functional Requirements

| ID | Functional Requirement | Deskripsi | Aktor | Priority |
|---|---|---|---|---|
| FR-01 | Registrasi Akun | User dapat mendaftar dengan nama, email, dan password; semua pendaftar otomatis berperan Anggota. Tersedia kolom opsional "Kode Pengurus" | Calon Pengguna | High |
| FR-02 | Login | User dapat masuk ke aplikasi menggunakan email & password | Pengurus, Anggota | High |
| FR-03 | Buat Event Langsung | Pengurus dapat membuat event baru (judul, lokasi, tanggal, kuota) tanpa perlu persetujuan | Pengurus | High |
| FR-04 | Ajukan Usulan Event | Anggota dapat mengajukan usulan event baru (lokasi, tanggal, alasan) | Anggota | High |
| FR-05 | Review Usulan Event | Pengurus dapat melihat daftar usulan masuk dan meninjau detailnya | Pengurus | High |
| FR-06 | Setujui/Tolak Usulan | Pengurus dapat menyetujui atau menolak usulan event, disertai alasan jika ditolak | Pengurus | High |
| FR-07 | Lihat Status Usulan | Anggota dapat melihat status usulan yang pernah diajukan (Menunggu/Disetujui/Ditolak) | Anggota | Medium |
| FR-08 | Notifikasi Respons Usulan | Sistem mengirim notifikasi ke anggota saat usulannya direspons pengurus | Anggota | Medium |
| FR-09 | Cari & Filter Event | Anggota dapat mencari dan memfilter event berdasarkan lokasi/tanggal | Anggota | High |
| FR-10 | Lihat Detail Event | Anggota dapat melihat informasi lengkap sebuah event | Pengurus, Anggota | High |
| FR-11 | RSVP Event | Anggota dapat mendaftar untuk mengikuti event yang tersedia | Anggota | High |
| FR-12 | Reminder Event | Sistem mengirim pengingat otomatis H-1 sebelum event berlangsung | Anggota | Medium |
| FR-13 | Upload Dokumentasi Before-After | Peserta dapat mengunggah foto sebelum & sesudah aksi bersih-bersih | Pengurus, Anggota | High |
| FR-14 | Input Estimasi Sampah | Pengurus/peserta dapat mencatat estimasi jumlah sampah yang terkumpul | Pengurus | Medium |
| FR-15 | Edit/Batalkan Event | Pengurus dapat mengubah detail event atau membatalkannya | Pengurus | Medium |
| FR-16 | Lihat Galeri Dampak | Pengguna dapat melihat dokumentasi before-after dari event yang sudah selesai | Pengurus, Anggota | Low |
| FR-17 | Kelola Profil | User dapat melihat dan mengedit data profil miliknya | Pengurus, Anggota | Low |
| FR-18 | Aktivasi Akses Pengurus (Kode Tetap) | **Tahap awal:** saat registrasi, user yang memasukkan Kode Pengurus yang sesuai dengan satu kode tetap di sistem otomatis berperan Pengurus; kode salah ditolak dengan pesan error. Dipilih agar pengerjaan cepat selesai, dan akan digantikan oleh FR-21 | Calon Pengguna | High |
| FR-19 | Pembatasan Akses Berdasarkan Peran | Fitur Pengurus (buat event, review usulan, edit/batalkan event, input estimasi sampah) tidak dapat diakses Anggota | Sistem | High |
| FR-20 | Logout | User dapat keluar dari akun dan kembali ke halaman Login | Pengurus, Anggota | Medium |
| FR-21 | Aktivasi Akses Pengurus (Kode Sekali Pakai) | **Pengembangan lanjutan (target pengganti FR-18):** kode Pengurus disimpan di database dengan status "belum dipakai"; saat registrasi sistem mengecek kode, jika valid akun menjadi Pengurus dan kode ditandai "sudah dipakai" sehingga tidak bisa dipakai lagi | Calon Pengguna, Sistem | Medium |

---

## 7. Aturan Peran & Registrasi

### Aturan Registrasi
- Pendaftaran **terbuka**: siapa saja boleh mendaftar sebagai Anggota, tanpa tes atau persetujuan.
- Form registrasi berisi: nama, email, password, dan kolom opsional **Kode Pengurus**.
- Kolom Kode Pengurus **kosong** → akun menjadi Anggota.
- Kode Pengurus **benar** → akun menjadi Pengurus.
- Kode Pengurus **salah** → muncul pesan error; user memperbaiki kode atau mengosongkannya.
- Kode Pengurus hanya dibagikan kepada orang yang ditunjuk.

### Tahapan Implementasi Kode Pengurus

| Tahap | Mekanisme | Keterangan |
|---|---|---|
| **Tahap Awal (prioritas sekarang)** | **Kode tetap:** satu kode yang sama untuk semua calon Pengurus, ditetapkan di sisi sistem | Dipilih supaya fitur cepat selesai. Kelemahannya: jika kode bocor, siapa saja bisa menjadi Pengurus, dan kode tidak bisa dibedakan per orang. Ini bersifat sementara |
| **Pengembangan Lanjutan (rencana akhir)** | **Kode sekali pakai berbasis database:** tiap kode dibuat terpisah, berstatus "belum dipakai", dan otomatis menjadi "sudah dipakai" setelah digunakan satu kali | Mekanisme yang direncanakan menggantikan kode tetap, karena lebih aman dan tiap undangan bisa dilacak. Detail: FR-21 |

Alur validasi kode sekali pakai (Pengembangan Lanjutan):
1. User mengisi Kode Pengurus di form Register.
2. Sistem mengecek ke database: apakah kode ada dan belum dipakai?
3. Jika valid, akun disimpan dengan peran Pengurus dan kode ditandai "sudah dipakai".
4. Jika tidak valid atau sudah dipakai, muncul pesan error.

### Hak Akses per Peran
| Aksi | Anggota | Pengurus |
|---|---|---|
| Lihat, cari, dan filter event | Ya | Ya |
| RSVP event | Ya | Ya |
| Ajukan usulan event | Ya | Tidak perlu (langsung membuat event) |
| Buat event langsung | Tidak | Ya |
| Review, setujui, atau tolak usulan | Tidak | Ya |
| Edit atau batalkan event | Tidak | Ya |
| Upload foto before-after | Ya (jika sudah RSVP) | Ya |
| Input estimasi sampah | Tidak | Ya |

### Status Data
- **Status Event:** Akan Datang → Berlangsung → Selesai (atau Dibatalkan)
- **Status Usulan:** Menunggu → Disetujui / Ditolak
- Usulan yang disetujui otomatis menjadi event berstatus Akan Datang. Event ini dibuat dengan kuota dan jam kosong (tanpa batas kuota), karena form usulan hanya berisi judul, lokasi, tanggal, dan alasan. Pengurus dapat melengkapinya melalui Edit Event (FR-15).
- Status event ditentukan otomatis dari tanggal dan jam; yang disimpan secara eksplisit hanya status Dibatalkan.
- Upload dokumentasi hanya dapat dilakukan saat event berstatus Berlangsung atau Selesai.

---

## 8. Daftar UI / Screen Lengkap

Total: **24 screen**, dibagi menjadi 3 tahap. Hanya Tahap 1 yang wajib untuk dikerjakan sekarang.

### Tahap 1 — MVP (13 screen, wajib dikerjakan)

| # | Nama UI | Akses | Fungsi | FR Terkait |
|---|---|---|---|---|
| 1 | Splash Screen | Semua | Loading awal, cek status login lalu arahkan ke Beranda atau Login | — |
| 2 | Login | Semua | Masuk dengan email & password | FR-02 |
| 3 | Register | Semua | Daftar akun (nama, email, password) + kolom opsional Kode Pengurus | FR-01, FR-18 |
| 4 | Beranda | Pengurus, Anggota | Event terdekat/terbaru; tombol aksi cepat menyesuaikan peran ("Buat Event" untuk Pengurus, "Ajukan Event" untuk Anggota) | FR-19 |
| 5 | Daftar Event (Cari & Filter) | Pengurus, Anggota | List event, pencarian, filter lokasi/tanggal | FR-09 |
| 6 | Detail Event | Pengurus, Anggota | Info lengkap event, daftar peserta, tombol RSVP (Anggota) atau Edit/Batalkan (Pengurus) | FR-10, FR-11, FR-15 |
| 7 | Profil | Pengurus, Anggota | Lihat/edit data diri, tampil peran, tombol Logout | FR-17, FR-20 |
| 8 | Form Buat Event | Pengurus | Buat event baru (juga dipakai ulang sebagai mode Edit Event) | FR-03, FR-15 |
| 9 | Daftar Usulan Masuk | Pengurus | List usulan event dari anggota | FR-05 |
| 10 | Detail Usulan (Setujui/Tolak) | Pengurus | Review satu usulan, setujui atau tolak dengan alasan | FR-06 |
| 11 | Form Ajukan Usulan Event | Anggota | Isi dan kirim usulan event ke pengurus | FR-04 |
| 12 | Status Usulan Saya | Anggota | List usulan yang pernah diajukan beserta statusnya | FR-07 |
| 13 | Upload Dokumentasi Event | Pengurus, Anggota | Upload foto before-after; estimasi sampah hanya untuk Pengurus | FR-13, FR-14 |

### Tahap 2 — Pelengkap (3 screen, dikerjakan jika MVP sudah stabil)

| # | Nama UI | Akses | Fungsi | FR Terkait |
|---|---|---|---|---|
| 14 | Pusat Notifikasi | Pengurus, Anggota | Daftar notifikasi (respons usulan, reminder event H-1) | FR-08, FR-12 |
| 15 | Galeri Dampak | Pengurus, Anggota | Kumpulan foto before-after dan data sampah dari event yang selesai | FR-16 |
| 16 | Lupa Password | Semua | Reset password lewat email | — |

### Tahap 3 — Pengembangan Masa Depan (8 screen, saat ini Out of Scope)

| # | Nama UI | Fungsi | Fitur Induk |
|---|---|---|---|
| 17 | Daftar Grup/Komunitas | List grup yang tersedia | Grup/Komunitas |
| 18 | Detail Grup | Info grup, anggota, dan event grup | Grup/Komunitas |
| 19 | Buat Grup | Form membuat grup baru | Grup/Komunitas |
| 20 | Peta Titik Rawan Sampah | Peta titik kotor hasil laporan pengguna beserta statusnya | Peta Titik Rawan |
| 21 | Form Lapor Titik Kotor | Tandai lokasi di peta, isi deskripsi dan foto | Peta Titik Rawan |
| 22 | Detail Titik Rawan | Info titik, status (Perlu Aksi / Terjadwal / Sudah Dibersihkan) | Peta Titik Rawan |
| 23 | Riwayat Kontribusi & Badge | Riwayat event dan badge non-kompetitif | Badge Kontribusi |
| 24 | Peta Event | Tampilan event dalam bentuk pin di peta | Peta Titik Rawan |

### Komponen & State Penting (bukan screen terpisah)

Bagian ini dicatat agar tidak terlupa saat desain dan coding.

| Komponen/State | Dipakai di | Keterangan |
|---|---|---|
| Dialog Tolak Usulan (kolom alasan) | Screen 10 | Pop-up input alasan saat Pengurus menolak |
| Dialog Konfirmasi Batalkan Event | Screen 6 | Konfirmasi sebelum event dibatalkan |
| Daftar Peserta Event | Screen 6 | Bagian di dalam Detail Event |
| Mode Edit Event | Screen 8 | Form yang sama dengan Buat Event, field terisi data lama |
| Badge status (Akan Datang/Berlangsung/Selesai/Dibatalkan, Menunggu/Disetujui/Ditolak) | Screen 5, 6, 9, 12 | Label berwarna pada kartu/detail |
| Pop-up/Badge Notifikasi | Semua screen | Indikator notifikasi sebelum Pusat Notifikasi (Tahap 2) tersedia |
| Empty State | Screen 5, 9, 12 | Tampilan saat belum ada data (belum ada event/usulan) |
| Loading & Error State | Semua screen | Indikator memuat dan pesan gagal koneksi |
| Validasi Form | Screen 3, 8, 11 | Pesan error untuk field kosong/tidak valid, termasuk Kode Pengurus salah |
