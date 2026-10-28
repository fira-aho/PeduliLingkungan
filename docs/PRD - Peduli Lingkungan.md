# PRD (Product Requirements Document)

## Peduli Lingkungan

---

## Metadata Dokumen

| Field                       | Keterangan                                                                        |
| --------------------------- | --------------------------------------------------------------------------------- |
| **Judul Produk/Fitur**      | Peduli Lingkungan — Aplikasi Komunitas Aksi Bersih-Bersih Lingkungan              |
| **Tim Inti (Stakeholders)** | _(belum ada pembagian peran; dikerjakan bersama)_                                 |
| **Anggota Kelompok**        | Andika Ferdianto, Mahsyuri Yudistira, Raffa Nugraha, Rafi Adriyan Ramadhan, Kevin |
| **Status Dokumen**          | Draft                                                                             |
| **Target Rilis**            | _(belum ditentukan)_                                                              |

### Riwayat Perubahan (Change Log)

| Tanggal    | Versi | Pengubah         | Perubahan                                                                                                                                                                                                                                                                                                                                                                             |
| ---------- | ----- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-10-07 | 0.1   | _(nama anggota)_ | Pembuatan draf awal PRD — latar belakang, tujuan, persona, ruang lingkup, dan fitur inti                                                                                                                                                                                                                                                                                              |
| 2026-10-07 | 0.2   | Kelompok         | Menambahkan tabel Functional Requirements (FR-01 s/d FR-17) dan menetapkan susunan Tim Inti                                                                                                                                                                                                                                                                                           |
| 2026-10-08 | 0.3   | Kelompok         | Revisi alur registrasi (semua pendaftar otomatis Anggota, Pengurus via kode undangan); revisi FR-01; menambah FR-18 s/d FR-20; menambah bagian Aturan Peran & Registrasi serta Daftar UI lengkap (MVP, Tahap Lanjutan, dan Pengembangan Masa Depan)                                                                                                                                   |
| 2026-10-08 | 0.4   | Kelompok         | Memperjelas implementasi Kode Pengurus: Tahap Awal memakai kode tetap (agar cepat selesai), dengan rencana pengembangan ke kode sekali pakai berbasis database; revisi FR-18, menambah FR-21, dan merevisi Aturan Registrasi                                                                                                                                                          |
| 2026-10-09 | 0.5   | Kelompok         | Menetapkan aturan event hasil usulan (kuota dan jam kosong, dilengkapi Pengurus lewat Edit Event) dan status event yang dihitung otomatis; disesuaikan dengan ERD baru                                                                                                                                                                                                                |
| 2026-10-09 | 0.6   | Kelompok         | Menghapus pembagian peran tim dari metadata (dikerjakan bersama); mengonfirmasi Supabase sebagai backend; pembagian paket kerja dipindahkan ke dokumen rencana pengembangan                                                                                                                                                                                                           |
| 2026-10-12 | 0.7   | Kelompok         | Menindaklanjuti masukan dosen: usulan wajib disertai proposal PDF dan rencana biaya; persetujuan usulan lewat Formulir Persetujuan (menggantikan aturan kuota dan jam kosong); notifikasi dan pengingat naik ke MVP; menambah FR-22 s/d FR-26, layar Formulir Persetujuan dan Pusat Notifikasi masuk Tahap 1; daftar UI menjadi 25 layar; Pusat Notifikasi dan lonceng khusus Anggota |
| 2026-10-13 | 0.8   | Kelompok         | Menutup celah alur dokumentasi: menambah titik masuk Dokumentasi di Detail Event (tombol untuk Anggota yang sudah mendaftar, kartu untuk Pengurus) saat event Berlangsung atau Selesai; menambah aturan navigasi per peran; memperjelas bahwa Kode Pengurus diperiksa aplikasi sebelum akun dibuat; menambah catatan pemetaan frame desain ke layar aplikasi                          |
| 2026-10-27 | 0.9   | Kelompok         | Menambah peran Admin yang mempromosikan Anggota menjadi Pengurus dan menurunkannya kembali (menggantikan kode pengurus), atas saran asisten dosen; menghapus FR-18 dan FR-21; merevisi FR-01 dan FR-19; menambah FR-27 s/d FR-29; menambah layar 26 Kelola Pengguna (Tahap 1 menjadi 16 layar, total 26); menambah persona Admin dan aturan promosi                                   |

---

## 1. Latar Belakang

Ajakan bersih-bersih lingkungan saat ini umumnya hanya disebarkan lewat media sosial pribadi (story WhatsApp/Instagram) yang sifatnya sementara dan mudah tenggelam oleh unggahan lain. Akibatnya, informasi event bersih-bersih sulit ditemukan kembali, sulit dilacak kepastiannya, dan tidak ada tempat terpusat bagi orang yang ingin berkontribusi untuk mencari kegiatan semacam ini.

Selain itu, belum ada mekanisme yang memastikan kelayakan sebuah event — siapa saja berpotensi mengklaim mengadakan kegiatan tanpa ada pihak yang memvalidasi kejelasan lokasi, waktu, maupun tujuannya. Dampak dari aksi bersih-bersih yang sudah dilakukan pun jarang terdokumentasi dengan baik, sehingga sulit menunjukkan hasil nyata dari kegiatan tersebut (tidak ada bukti before-after, tidak ada data jumlah sampah yang berhasil dikumpulkan).

Pengajuan kegiatan oleh warga atau relawan juga jarang disertai dokumen pendukung seperti proposal, sehingga pengurus sulit menilai kelayakan sebuah usulan. Kegiatan bersih-bersih juga membutuhkan biaya (peralatan, konsumsi, dan kebutuhan lain) yang sering tidak direncanakan dan tidak terlihat secara terbuka. Terakhir, pengaju usulan tidak mendapat kabar yang jelas tentang hasil usulannya, dan peserta mudah lupa jadwal event yang sudah mereka daftar.

**Masalah yang diselesaikan:**

- Ajakan bersih-bersih lingkungan tersebar tidak terkoordinasi dan sulit dilacak
- Tidak ada mekanisme validasi kelayakan sebuah event sebelum dipublikasikan
- Usulan event tidak disertai dokumen pendukung sehingga sulit dinilai kelayakannya
- Kebutuhan biaya kegiatan (peralatan, konsumsi, dan lainnya) tidak direncanakan dan tidak terlihat oleh pihak yang menyetujui maupun peserta
- Pengaju usulan tidak mendapat kabar hasil usulannya, dan peserta lupa jadwal event yang sudah didaftar
- Dampak aksi bersih-bersih jarang terdokumentasi secara jelas dan terukur
- Relawan kesulitan menemukan event bersih-bersih tepercaya di daerah tertentu

---

## 2. Tujuan

Produk ini dibuat untuk:

1. Menyediakan wadah terpusat bagi pengurus untuk membuat dan mengelola event bersih-bersih lingkungan secara terstruktur
2. Memberikan jalur partisipasi bagi anggota melalui pengajuan usulan event, sehingga ide kegiatan tidak terbatas hanya pada pengurus
3. Menjaga kualitas dan keabsahan event melalui proses tinjauan/persetujuan oleh pengurus sebelum event dipublikasikan
4. Memastikan usulan dinilai dengan dasar yang jelas melalui proposal dan rencana biaya yang dilampirkan
5. Mencatat dan menampilkan rencana biaya kegiatan secara transparan (tanpa mengelola uang)
6. Mempermudah anggota menemukan dan bergabung ke event bersih-bersih terdekat
7. Memberi tahu pengaju tentang hasil usulannya, dan mengingatkan peserta akan event yang sudah didaftar
8. Mendokumentasikan dampak nyata dari setiap event (foto before-after, estimasi jumlah sampah terkumpul)

---

## 3. Persona Pengguna & Skenario

### Persona 1 — Pengurus

**Nama (contoh):** Dimas, 24 tahun, koordinator komunitas lingkungan lokal **Kebutuhan:** Mengelola kegiatan bersih-bersih secara terorganisir, memastikan setiap event yang terbit jelas, layak, dan biayanya terencana.

**Skenario:** Dimas membuka daftar Usulan Masuk dan memilih salah satu usulan. Ia membaca alasan, membuka proposal PDF yang dilampirkan, dan memeriksa rencana biaya yang diajukan. Karena usulannya layak, ia menekan Setujui, lalu mengisi Formulir Persetujuan: tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana, dan catatan untuk pengaju. Begitu disimpan, event terbit dan pengaju mendapat notifikasi. Untuk usulan lain yang belum layak, Dimas menekan Tolak dan menulis alasan, yang akan diterima pengaju lewat notifikasi. Di waktu lain, Dimas juga langsung membuat event sendiri untuk kegiatan rutin komunitasnya, lengkap dengan rencana biayanya.

### Persona 2 — Anggota

**Nama (contoh):** Sari, 20 tahun, mahasiswa yang peduli isu lingkungan **Kebutuhan:** Mencari kegiatan bersih-bersih yang bisa diikuti, dan menyalurkan ide lokasi yang menurutnya perlu dibersihkan.

**Skenario:** Sari melihat tumpukan sampah di sekitar taman dekat kosnya. Ia membuka aplikasi dan mengisi form usulan: judul, lokasi, tanggal, alasan, estimasi biaya (peralatan, konsumsi, lain-lain), sumber dana, dan mengunggah proposal dalam bentuk PDF. Setelah dikirim, ia menunggu. Beberapa hari kemudian lonceng di aplikasinya menampilkan notifikasi bahwa usulannya disetujui (atau ditolak, lengkap dengan alasannya). Sari mendaftar (RSVP) ke event tersebut, dan aplikasi menjadwalkan pengingat H-1. Ia hadir pada hari pelaksanaan dan mengunggah foto before-after sebagai dokumentasi kontribusinya.

### Persona 3 — Admin

**Nama (contoh):** Bima, 22 tahun, ketua komunitas yang memegang akun Admin **Kebutuhan:** Memastikan hanya orang yang dipercaya yang menjadi Pengurus, tanpa membagikan kode rahasia dan tanpa membuat anggota mendaftar ulang.

**Skenario:** Sari sudah beberapa kali mengikuti event dan diminta membantu mengelola kegiatan. Bima membuka Profil, menekan kartu Kelola Pengguna, lalu mencari nama Sari. Karena ada dua akun bernama Sari, ia memeriksa email dan tanggal bergabungnya untuk memilih yang benar. Bima menekan Jadikan Pengurus dan mengonfirmasi di dialog. Sari tidak perlu membuat akun baru: saat ia masuk lagi, aplikasinya menampilkan menu Pengurus. Jika suatu saat Sari tidak lagi bertugas, Bima dapat menurunkannya kembali menjadi Anggota lewat layar yang sama.

---

## 4. Ruang Lingkup Proyek

### In Scope (Termasuk dalam pengembangan saat ini)

- Sistem autentikasi dengan tiga peran: Anggota, Pengurus, dan Admin (pendaftaran terbuka; semua pendaftar otomatis menjadi Anggota, dan peran Pengurus diberikan oleh Admin)
- Admin dapat melihat daftar pengguna, mencari, dan mengubah peran Anggota menjadi Pengurus atau sebaliknya, dengan konfirmasi dan pencatatan otomatis
- Pengurus dapat membuat event secara langsung, termasuk rencana biaya dan sumber dana
- Anggota dapat mengajukan usulan event untuk ditinjau pengurus, dengan proposal PDF wajib, rencana biaya, dan sumber dana
- Pengurus dapat menolak usulan (dengan alasan) atau menyetujuinya lewat Formulir Persetujuan
- Anggota dapat mencari, melihat detail, dan mendaftar (RSVP) ke event
- Rencana biaya kegiatan: tiga kategori (Peralatan, Konsumsi, Lain-lain) dengan total otomatis, serta label sumber dana (hanya pencatatan, tanpa transaksi uang)
- Notifikasi dalam aplikasi (Pusat Notifikasi) untuk hasil usulan, dan pengingat H-1 setelah mendaftar event
- Dokumentasi dampak event (upload foto before-after, estimasi jumlah sampah)

### Out of Scope (Belum termasuk dalam tahap ini)

- Fitur Grup/Komunitas (pembentukan grup resmi, keanggotaan grup)
- Peta titik rawan sampah (pelaporan lokasi kotor secara crowdsourced di luar alur pengajuan event)
- Sistem badge/riwayat kontribusi personal
- Fitur sosial tambahan (komentar, chat antar pengguna, dsb.)
- Pengelolaan uang: pembayaran, donasi, iuran peserta, dan pembukuan kas komunitas (aplikasi hanya mencatat rencana biaya)
- Realisasi biaya setelah event (FR-26): direncanakan sebagai pengembangan lanjutan
- Notifikasi push yang muncul saat aplikasi tertutup (notifikasi dalam aplikasi dan pengingat lokal sudah cukup untuk tahap ini)
- Notifikasi ke Pengurus untuk usulan baru (Pengurus melihat usulan lewat daftar Usulan Masuk)
- Seleksi/persetujuan/tes untuk pendaftaran Anggota (pendaftaran dibuat terbuka)
- Anggota mengajukan diri menjadi Pengurus lewat aplikasi (Pengurus ditunjuk oleh Admin)
- Pembuatan atau pencabutan peran Admin dari aplikasi (Admin dibuat manual oleh pemilik proyek di dashboard database)
- Tampilan riwayat perubahan peran di aplikasi (perubahan sudah dicatat otomatis di database)
- Notifikasi ke pengguna saat perannya berubah

---

## 5. Fitur Inti yang Wajib Ada (MVP)

1. **Login/Register** — pendaftaran terbuka, semua pendaftar otomatis menjadi Anggota; peran Pengurus diberikan oleh Admin
2. **Buat Event (Pengurus)** — pengurus membuat event: judul, lokasi, tanggal, jam, kuota, perlengkapan, rencana biaya, dan sumber dana
3. **Ajukan Event (Anggota)** — anggota mengirim usulan event beserta proposal PDF (wajib), rencana biaya, dan sumber dana
4. **Review Usulan (Pengurus)** — pengurus membuka proposal dan rencana biaya, lalu menolak dengan alasan atau menyetujui lewat Formulir Persetujuan
5. **Cari & Ikut Event** — anggota melihat daftar event dan mendaftar (RSVP)
6. **Dokumentasi Dampak** — upload foto before-after + estimasi jumlah sampah setelah event selesai
7. **Notifikasi & Pengingat** — pengaju mendapat notifikasi saat usulan disetujui atau ditolak; peserta mendapat pengingat H-1 setelah mendaftar
8. **Kelola Peran (Admin)** — Admin mencari pengguna dan mempromosikan Anggota menjadi Pengurus atau menurunkannya, dengan konfirmasi

---

## 6. Functional Requirements

| ID    | Functional Requirement                    | Deskripsi                                                                                                                                                                                                                                                                                                                                                                                                             | Aktor             | Priority |
| ----- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------- | -------- |
| FR-01 | Registrasi Akun                           | User dapat mendaftar dengan nama, email, dan password; semua pendaftar otomatis berperan Anggota                                                                                                                                                                                                                                                                                                                      | Calon Pengguna    | High     |
| FR-02 | Login                                     | User dapat masuk ke aplikasi menggunakan email & password                                                                                                                                                                                                                                                                                                                                                             | Pengurus, Anggota | High     |
| FR-03 | Buat Event Langsung                       | Pengurus dapat membuat event baru (judul, lokasi, tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana) tanpa perlu persetujuan                                                                                                                                                                                                                                                            | Pengurus          | High     |
| FR-04 | Ajukan Usulan Event                       | Anggota dapat mengajukan usulan event baru (judul, lokasi, tanggal, alasan) beserta proposal PDF, rencana biaya, dan sumber dana. Semua isian tersebut wajib                                                                                                                                                                                                                                                          | Anggota           | High     |
| FR-05 | Review Usulan Event                       | Pengurus dapat melihat daftar usulan masuk, meninjau detailnya, membuka proposal, dan melihat rencana biaya                                                                                                                                                                                                                                                                                                           | Pengurus          | High     |
| FR-06 | Tolak Usulan                              | Pengurus dapat menolak usulan melalui dialog dengan kolom alasan penolakan yang wajib diisi                                                                                                                                                                                                                                                                                                                           | Pengurus          | High     |
| FR-07 | Lihat Status Usulan                       | Anggota dapat melihat status usulan yang pernah diajukan (Menunggu/Disetujui/Ditolak) beserta alasan penolakan                                                                                                                                                                                                                                                                                                        | Anggota           | Medium   |
| FR-08 | Notifikasi Respons Usulan                 | Sistem membuat notifikasi untuk pengaju saat usulannya disetujui (disertai catatan pengurus jika ada) atau ditolak (disertai alasan)                                                                                                                                                                                                                                                                                  | Anggota           | High     |
| FR-09 | Cari & Filter Event                       | Anggota dapat mencari dan memfilter event berdasarkan lokasi/tanggal                                                                                                                                                                                                                                                                                                                                                  | Anggota           | High     |
| FR-10 | Lihat Detail Event                        | Pengguna dapat melihat informasi lengkap sebuah event, termasuk rencana biaya, sumber dana, dan penanda "Pengingat aktif" setelah mendaftar                                                                                                                                                                                                                                                                           | Pengurus, Anggota | High     |
| FR-11 | RSVP Event                                | Anggota dapat mendaftar untuk mengikuti event yang tersedia                                                                                                                                                                                                                                                                                                                                                           | Anggota           | High     |
| FR-12 | Pengingat Event                           | Setelah mendaftar (RSVP), aplikasi menjadwalkan pengingat H-1 berupa notifikasi pada perangkat                                                                                                                                                                                                                                                                                                                        | Anggota           | High     |
| FR-13 | Upload Dokumentasi Before-After           | Peserta dapat mengunggah foto sebelum & sesudah aksi bersih-bersih                                                                                                                                                                                                                                                                                                                                                    | Pengurus, Anggota | High     |
| FR-14 | Input Estimasi Sampah                     | Pengurus dapat mencatat estimasi jumlah sampah yang terkumpul                                                                                                                                                                                                                                                                                                                                                         | Pengurus          | Medium   |
| FR-15 | Edit/Batalkan Event                       | Pengurus dapat mengubah detail event (termasuk jam, kuota, dan rencana biaya) atau membatalkannya                                                                                                                                                                                                                                                                                                                     | Pengurus          | Medium   |
| FR-16 | Lihat Galeri Dampak                       | Pengguna dapat melihat dokumentasi before-after dari event yang sudah selesai                                                                                                                                                                                                                                                                                                                                         | Pengurus, Anggota | Low      |
| FR-17 | Kelola Profil                             | User dapat melihat dan mengedit data profil miliknya                                                                                                                                                                                                                                                                                                                                                                  | Pengurus, Anggota | Low      |
| FR-18 | _(Dihapus pada v0.9)_                     | Kode Pengurus dihapus dan digantikan oleh FR-27 dan FR-28. Nomor ini tidak dipakai lagi                                                                                                                                                                                                                                                                                                                               | -                 | -        |
| FR-19 | Pembatasan Akses Berdasarkan Peran        | Fitur Pengurus (buat event, review dan setujui/tolak usulan, edit/batalkan event, input estimasi sampah) tidak dapat diakses Anggota. Fitur Admin (daftar pengguna dan ubah peran) hanya dapat diakses Admin. Peran hanya dapat diubah lewat fungsi khusus Admin, dan pengguna tidak dapat mengubah perannya sendiri. Proposal hanya dapat dibuka oleh pengaju dan Pengurus; notifikasi hanya dapat dibaca pemiliknya | Sistem            | High     |
| FR-20 | Logout                                    | User dapat keluar dari akun dan kembali ke halaman Login                                                                                                                                                                                                                                                                                                                                                              | Pengurus, Anggota | Medium   |
| FR-21 | _(Dihapus pada v0.9)_                     | Kode Pengurus sekali pakai dibatalkan karena kode Pengurus dihapus. Nomor ini tidak dipakai lagi                                                                                                                                                                                                                                                                                                                      | -                 | -        |
| FR-22 | Unggah dan Lihat Proposal                 | Anggota mengunggah proposal berformat PDF (maksimal 5 MB) saat mengajukan usulan; file ditolak jika bukan PDF atau melebihi batas. Pengaju dan Pengurus dapat membuka proposal tersebut                                                                                                                                                                                                                               | Anggota, Pengurus | High     |
| FR-23 | Rencana Biaya dan Sumber Dana             | Pengguna mengisi rencana biaya dalam rupiah untuk tiga kategori (Peralatan, Konsumsi, Lain-lain) dengan total dihitung otomatis, serta memilih satu sumber dana (Kas komunitas, Sponsor, Donasi, Swadaya peserta). Hanya pencatatan, tanpa transaksi uang                                                                                                                                                             | Pengurus, Anggota | High     |
| FR-24 | Setujui Usulan Lewat Formulir Persetujuan | Saat Pengurus menekan Setujui, muncul Formulir Persetujuan berisi tanggal, jam mulai dan selesai (wajib), kuota (opsional), perlengkapan (opsional), rencana biaya dan sumber dana (terisi dari usulan, bisa diubah), dan catatan untuk pengaju (opsional). Setelah disimpan, usulan berstatus Disetujui dan event terbit                                                                                             | Pengurus          | High     |
| FR-25 | Pusat Notifikasi                          | Anggota dapat melihat daftar notifikasinya, melihat penanda belum dibaca (lencana pada ikon lonceng), dan menandai notifikasi sebagai sudah dibaca. Pada tahap ini Pengurus belum menerima notifikasi                                                                                                                                                                                                                 | Anggota           | High     |
| FR-26 | Realisasi Biaya                           | **Pengembangan lanjutan:** setelah event selesai, Pengurus dapat mencatat biaya yang benar-benar terpakai untuk dibandingkan dengan rencana                                                                                                                                                                                                                                                                           | Pengurus          | Low      |
| FR-27 | Kelola Pengguna                           | Admin dapat melihat daftar pengguna (nama, email, peran, tanggal bergabung) dan mencari berdasarkan nama atau email. Email hanya terlihat oleh Admin                                                                                                                                                                                                                                                                  | Admin             | High     |
| FR-28 | Ubah Peran                                | Admin dapat mengubah peran Anggota menjadi Pengurus (promosi) dan Pengurus menjadi Anggota (penurunan) setelah konfirmasi, tanpa pengguna membuat akun baru. Admin tidak dapat mengubah perannya sendiri maupun peran Admin lain                                                                                                                                                                                      | Admin             | High     |
| FR-29 | Pencatatan Perubahan Peran                | Setiap perubahan peran dicatat otomatis oleh sistem (siapa mengubah siapa, dari peran apa ke peran apa, kapan). Tampilan riwayat belum termasuk tahap ini                                                                                                                                                                                                                                                             | Sistem            | Medium   |

_Catatan: Admin memiliki seluruh kemampuan Pengurus, sehingga baris yang menyebut Pengurus sebagai aktor juga berlaku untuk Admin._

---

## 7. Aturan Peran, Registrasi, dan Alur Usulan

### Peran

- **Anggota:** pengguna biasa. Semua pendaftar baru otomatis menjadi Anggota.
- **Pengurus:** mengelola event dan usulan. Menjadi Pengurus hanya lewat promosi oleh Admin (tidak ada kode).
- **Admin:** memiliki seluruh kemampuan Pengurus, ditambah mengelola peran pengguna. Admin tidak mengajukan usulan.

### Aturan Registrasi

- Pendaftaran **terbuka**: siapa saja boleh mendaftar sebagai Anggota, tanpa tes atau persetujuan.
- Form registrasi berisi: nama, email, dan password.
- Semua akun baru berperan Anggota. Peran ditentukan oleh server, bukan oleh aplikasi.

### Aturan Promosi dan Penurunan Peran

- **Hanya Admin** yang dapat mengubah peran, lewat layar Kelola Pengguna (layar 26) yang dibuka dari Profil Admin.
- Perubahan yang diizinkan: Anggota menjadi Pengurus (promosi) dan Pengurus menjadi Anggota (penurunan).
- Admin **tidak dapat** mengubah perannya sendiri maupun peran Admin lain. Peran Admin hanya dibuat atau dicabut secara manual oleh pemilik proyek di dashboard database, sehingga tidak ada jalan menjadi Admin dari aplikasi.
- Admin melihat nama, **email**, peran, dan tanggal bergabung agar bisa membedakan akun yang bernama sama. Email hanya terlihat oleh Admin.
- Setiap perubahan dikonfirmasi lewat dialog dan dicatat otomatis (siapa mengubah siapa, dari peran apa ke peran apa, kapan).
- Pengguna yang perannya berubah tidak perlu membuat akun baru. Perubahan terlihat setelah ia masuk lagi atau memuat ulang aplikasi.
- Event dan usulan yang pernah ditangani seorang Pengurus tetap ada setelah ia diturunkan.

### Hak Akses per Peran

| Aksi                                                        | Anggota                 | Pengurus                             | Admin                               |
| ----------------------------------------------------------- | ----------------------- | ------------------------------------ | ----------------------------------- |
| Lihat, cari, dan filter event                               | Ya                      | Ya                                   | Ya                                  |
| RSVP event                                                  | Ya                      | Ya                                   | Ya                                  |
| Ajukan usulan event (dengan proposal PDF dan rencana biaya) | Ya                      | Tidak perlu (langsung membuat event) | Tidak perlu                         |
| Buka proposal                                               | Hanya proposal miliknya | Semua proposal                       | Semua proposal                      |
| Buat event langsung                                         | Tidak                   | Ya                                   | Ya                                  |
| Tolak usulan atau setujui lewat Formulir Persetujuan        | Tidak                   | Ya                                   | Ya                                  |
| Edit atau batalkan event (termasuk rencana biaya)           | Tidak                   | Ya                                   | Ya                                  |
| Upload foto before-after                                    | Ya (jika sudah RSVP)    | Ya                                   | Ya                                  |
| Input estimasi sampah                                       | Tidak                   | Ya                                   | Ya                                  |
| Lihat dan tandai dibaca notifikasi                          | Ya (hanya miliknya)     | Tidak ada notifikasi pada tahap ini  | Tidak ada notifikasi pada tahap ini |
| Lihat daftar pengguna (termasuk email)                      | Tidak                   | Tidak                                | Ya                                  |
| Ubah peran Anggota dan Pengurus                             | Tidak                   | Tidak                                | Ya                                  |

### Aturan Proposal

- Proposal **wajib** diunggah saat mengajukan usulan.
- Format **PDF**, ukuran maksimal **5 MB**. File lain atau yang lebih besar ditolak dengan pesan error.
- File bersifat privat: hanya pengaju dan Pengurus yang dapat membukanya.

### Aturan Rencana Biaya

- Tiga kategori dalam rupiah: **Peralatan**, **Konsumsi**, **Lain-lain**. Total dihitung otomatis.
- **Sumber dana** dipilih satu: Kas komunitas, Sponsor, Donasi, atau Swadaya peserta. Ini hanya label informasi.
- Aplikasi **tidak memproses uang** dan tidak menyimpan saldo kas, pembayaran, ataupun donasi.
- Pengaju mengisi **estimasi** pada usulan. Pada Formulir Persetujuan, Pengurus dapat menyesuaikannya, dan hasilnya menjadi rencana biaya event.
- Rencana biaya event tampil di Detail Event dan dapat diubah Pengurus lewat Edit Event.
- Realisasi biaya setelah event (FR-26) masuk pengembangan lanjutan.

### Aturan Persetujuan dan Penolakan Usulan

- **Tolak:** Pengurus mengisi alasan penolakan (wajib). Status usulan menjadi Ditolak dan pengaju menerima notifikasi berisi alasan.
- **Setujui:** Pengurus mengisi Formulir Persetujuan. Jam mulai dan jam selesai wajib; kuota boleh kosong (berarti tanpa batas). Setelah disimpan, status usulan menjadi Disetujui, event baru terbit dengan data formulir, dan pengaju menerima notifikasi.
- Judul dan lokasi event disalin dari usulan, dan dapat diubah lewat Edit Event.

### Aturan Notifikasi dan Pengingat

- **Pusat Notifikasi** memuat notifikasi dari sistem untuk pengaju: usulan disetujui (dengan catatan pengurus jika ada) dan usulan ditolak (dengan alasan). Lonceng menampilkan lencana jika ada yang belum dibaca. Pada tahap ini hanya Anggota yang menerima notifikasi dan melihat lonceng; Pengurus belum.
- **Pengingat H-1** dijadwalkan di perangkat saat anggota mendaftar event, dan muncul sebagai notifikasi perangkat. Pengingat ini tidak tercatat di Pusat Notifikasi.
- Keterbatasan yang diterima di tahap ini: notifikasi di Pusat Notifikasi hanya terlihat saat aplikasi dibuka (bukan push), dan pengingat yang sudah terjadwal tidak otomatis menyesuaikan jika event kemudian diubah atau dibatalkan.

### Status Data

- **Status Event:** Akan Datang → Berlangsung → Selesai (atau Dibatalkan)
- **Status Usulan:** Menunggu → Disetujui / Ditolak
- Status event ditentukan otomatis dari tanggal dan jam; yang disimpan secara eksplisit hanya status Dibatalkan.
- Upload dokumentasi hanya dapat dilakukan saat event berstatus Berlangsung atau Selesai (tidak untuk event Dibatalkan), dan Anggota harus sudah mendaftar ke event itu. Pintu masuknya ada di Detail Event: Anggota yang sudah mendaftar melihat tombol "Unggah Dokumentasi", Pengurus melihat kartu "Dokumentasi" dengan tombol yang sama.

### Navigasi Bawah per Peran

- **Anggota:** Beranda, Event, Usulan (Usulan Saya), Profil.
- **Pengurus:** Beranda, Event, Usulan Masuk, Profil.
- **Admin:** sama dengan Pengurus. Layar Profil Admin menampilkan kartu "Kelola Pengguna" yang membuka layar 26.
- Layar yang dipakai kedua peran (Daftar Event, Profil) menampilkan navigasi sesuai peran pengguna yang sedang masuk.

---

## 8. Daftar UI / Screen Lengkap

Total: **26 screen**, dibagi menjadi 3 tahap. Hanya Tahap 1 (16 screen) yang wajib untuk dikerjakan sekarang. Nomor 26 sengaja diletakkan di urutan terakhir agar nomor layar lain tidak bergeser.

_Catatan: desain di Stitch berjumlah 36 frame karena memuat varian peran dan kondisi (kosong, memuat, error, dialog). Di kode, varian itu digabung menjadi satu layar per baris di bawah ini. Pemetaannya ada di dokumen rencana pengembangan._

### Tahap 1 — MVP (16 screen, wajib dikerjakan)

| #   | Nama UI                       | Akses                    | Fungsi                                                                                                                                                                                                                                                                                                       | FR Terkait                               |
| --- | ----------------------------- | ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------- |
| 1   | Splash Screen                 | Semua                    | Loading awal, cek status login lalu arahkan ke Beranda atau Login                                                                                                                                                                                                                                            | —                                        |
| 2   | Login                         | Semua                    | Masuk dengan email & password                                                                                                                                                                                                                                                                                | FR-02                                    |
| 3   | Register                      | Semua                    | Daftar akun (nama, email, password). Semua akun baru menjadi Anggota                                                                                                                                                                                                                                         | FR-01                                    |
| 4   | Beranda                       | Pengurus, Anggota        | Event terdekat/terbaru; tombol aksi cepat menyesuaikan peran ("Buat Event" untuk Pengurus, "Ajukan Event" untuk Anggota); ikon lonceng dengan lencana notifikasi (khusus Anggota)                                                                                                                            | FR-19, FR-25                             |
| 5   | Daftar Event (Cari & Filter)  | Pengurus, Anggota        | List event, pencarian, filter lokasi/tanggal                                                                                                                                                                                                                                                                 | FR-09                                    |
| 6   | Detail Event                  | Pengurus, Anggota        | Info lengkap event, rencana biaya dan sumber dana, daftar peserta, tombol RSVP (Anggota) atau Edit/Batalkan (Pengurus), penanda "Pengingat aktif" setelah mendaftar. Saat event Berlangsung atau Selesai: tombol "Unggah Dokumentasi" untuk Anggota yang sudah mendaftar, kartu "Dokumentasi" untuk Pengurus | FR-10, FR-11, FR-12, FR-13, FR-15, FR-23 |
| 7   | Profil                        | Pengurus, Anggota, Admin | Lihat/edit data diri, tampil peran, tombol Logout. Khusus Admin: kartu "Kelola Pengguna" yang membuka layar 26                                                                                                                                                                                               | FR-17, FR-20, FR-27                      |
| 8   | Form Buat Event               | Pengurus                 | Buat event baru, termasuk bagian rencana biaya dan sumber dana (juga dipakai ulang sebagai mode Edit Event)                                                                                                                                                                                                  | FR-03, FR-15, FR-23                      |
| 9   | Daftar Usulan Masuk           | Pengurus                 | List usulan event dari anggota                                                                                                                                                                                                                                                                               | FR-05                                    |
| 10  | Detail Usulan (Setujui/Tolak) | Pengurus                 | Review satu usulan: kartu proposal (lihat/unduh), rencana biaya, sumber dana. Tombol Tolak membuka dialog alasan, tombol Setujui membuka Formulir Persetujuan                                                                                                                                                | FR-05, FR-06, FR-22                      |
| 11  | Form Ajukan Usulan Event      | Anggota                  | Isi usulan, unggah proposal PDF, isi rencana biaya dan sumber dana, lalu kirim ke pengurus                                                                                                                                                                                                                   | FR-04, FR-22, FR-23                      |
| 12  | Status Usulan Saya            | Anggota                  | List usulan yang pernah diajukan beserta statusnya dan alasan penolakan                                                                                                                                                                                                                                      | FR-07                                    |
| 13  | Upload Dokumentasi Event      | Pengurus, Anggota        | Upload foto before-after; estimasi sampah hanya untuk Pengurus. Dibuka dari Detail Event (layar 6) saat event Berlangsung atau Selesai                                                                                                                                                                       | FR-13, FR-14                             |
| 14  | Formulir Persetujuan Usulan   | Pengurus                 | Tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana, catatan untuk pengaju; tombol "Setujui dan Terbitkan Event"                                                                                                                                                                 | FR-24, FR-23                             |
| 15  | Pusat Notifikasi              | Anggota                  | Daftar notifikasi (usulan disetujui atau ditolak), penanda belum dibaca, tandai dibaca                                                                                                                                                                                                                       | FR-08, FR-25                             |
| 26  | Kelola Pengguna               | Admin                    | Daftar pengguna (nama, email, peran, tanggal bergabung), pencarian, filter peran, dan tombol ubah peran dengan dialog konfirmasi. Dibuka dari Profil Admin                                                                                                                                                   | FR-27, FR-28                             |

### Tahap 2 — Pelengkap (2 screen, dikerjakan jika MVP sudah stabil)

| #   | Nama UI       | Akses             | Fungsi                                                             | FR Terkait |
| --- | ------------- | ----------------- | ------------------------------------------------------------------ | ---------- |
| 16  | Galeri Dampak | Pengurus, Anggota | Kumpulan foto before-after dan data sampah dari event yang selesai | FR-16      |
| 17  | Lupa Password | Semua             | Reset password lewat email                                         | —          |

### Tahap 3 — Pengembangan Masa Depan (8 screen, saat ini Out of Scope)

| #   | Nama UI                    | Fungsi                                                          | Fitur Induk      |
| --- | -------------------------- | --------------------------------------------------------------- | ---------------- |
| 18  | Daftar Grup/Komunitas      | List grup yang tersedia                                         | Grup/Komunitas   |
| 19  | Detail Grup                | Info grup, anggota, dan event grup                              | Grup/Komunitas   |
| 20  | Buat Grup                  | Form membuat grup baru                                          | Grup/Komunitas   |
| 21  | Peta Titik Rawan Sampah    | Peta titik kotor hasil laporan pengguna beserta statusnya       | Peta Titik Rawan |
| 22  | Form Lapor Titik Kotor     | Tandai lokasi di peta, isi deskripsi dan foto                   | Peta Titik Rawan |
| 23  | Detail Titik Rawan         | Info titik, status (Perlu Aksi / Terjadwal / Sudah Dibersihkan) | Peta Titik Rawan |
| 24  | Riwayat Kontribusi & Badge | Riwayat event dan badge non-kompetitif                          | Badge Kontribusi |
| 25  | Peta Event                 | Tampilan event dalam bentuk pin di peta                         | Peta Titik Rawan |

### Komponen & State Penting (bukan screen terpisah)

Bagian ini dicatat agar tidak terlupa saat desain dan coding.

| Komponen/State                                                                        | Dipakai di                                  | Keterangan                                                                                            |
| ------------------------------------------------------------------------------------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| Dialog Tolak Usulan (kolom alasan)                                                    | Screen 10                                   | Pop-up input alasan saat Pengurus menolak                                                             |
| Dialog/umpan balik sukses persetujuan                                                 | Screen 14                                   | Pesan bahwa usulan disetujui, event terbit, dan pengaju akan diberi tahu                              |
| Dialog Konfirmasi Batalkan Event                                                      | Screen 6                                    | Konfirmasi sebelum event dibatalkan                                                                   |
| Komponen Rencana Biaya (3 kategori, total otomatis, sumber dana)                      | Screen 8, 11, 14; tampilan baca di 6 dan 10 | Satu komponen bersama untuk mengisi dan menampilkan rencana biaya                                     |
| Kartu Proposal (nama file, tombol lihat/unduh)                                        | Screen 10; pemilih file di screen 11        | Pratinjau dan akses file PDF                                                                          |
| Error unggah proposal                                                                 | Screen 11                                   | Pesan saat file bukan PDF atau melebihi 5 MB                                                          |
| Daftar Peserta Event                                                                  | Screen 6                                    | Bagian di dalam Detail Event                                                                          |
| Penanda "Pengingat aktif"                                                             | Screen 6                                    | Muncul setelah anggota mendaftar                                                                      |
| Mode Edit Event                                                                       | Screen 8                                    | Form yang sama dengan Buat Event, field terisi data lama                                              |
| Badge status (Akan Datang/Berlangsung/Selesai/Dibatalkan, Menunggu/Disetujui/Ditolak) | Screen 5, 6, 9, 12                          | Label berwarna pada kartu/detail                                                                      |
| Lencana notifikasi pada ikon lonceng                                                  | Screen 4 (versi Anggota)                    | Penanda jumlah notifikasi belum dibaca                                                                |
| Empty State                                                                           | Screen 5, 9, 12, 15, 26                     | Tampilan saat belum ada data (belum ada event/usulan/notifikasi, atau pencarian pengguna tanpa hasil) |
| Dialog Konfirmasi Ubah Peran                                                          | Screen 26                                   | Konfirmasi sebelum promosi atau penurunan, menyebut nama pengguna dan peran barunya                   |
| Kartu "Kelola Pengguna"                                                               | Screen 7 (khusus Admin)                     | Pintu masuk ke layar 26, tidak terlihat oleh Anggota dan Pengurus                                     |
| Loading & Error State                                                                 | Semua screen                                | Indikator memuat dan pesan gagal koneksi                                                              |
| Validasi Form                                                                         | Screen 3, 8, 11, 14                         | Pesan error untuk field kosong atau tidak valid                                                       |
