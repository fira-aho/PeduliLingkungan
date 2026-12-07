# PRD (Product Requirements Document)

## Peduli Lingkungan

---

## Metadata Dokumen

| Field | Keterangan |
| --- | --- |
| **Judul Produk/Fitur** | Peduli Lingkungan — Aplikasi Komunitas Aksi Bersih-Bersih Lingkungan |
| **Tim Inti (Stakeholders)** | *(belum ada pembagian peran; dikerjakan bersama)* |
| **Anggota Kelompok** | Andika Ferdianto, Mahsyuri Yudistira, Raffa Nugraha, Rafi Adriyan Ramadhan, Kevin |
| **Status Dokumen** | Draft |
| **Target Rilis** | *(belum ditentukan)* |

### Riwayat Perubahan (Change Log)

| Tanggal | Versi | Pengubah | Perubahan |
| --- | --- | --- | --- |
| 2026-10-07 | 0.1 | *(nama anggota)* | Pembuatan draf awal PRD — latar belakang, tujuan, persona, ruang lingkup, dan fitur inti |
| 2026-10-07 | 0.2 | Kelompok | Menambahkan tabel Functional Requirements (FR-01 s/d FR-17) dan menetapkan susunan Tim Inti |
| 2026-10-08 | 0.3 | Kelompok | Revisi alur registrasi (semua pendaftar otomatis Anggota, Pengurus via kode undangan); revisi FR-01; menambah FR-18 s/d FR-20; menambah bagian Aturan Peran & Registrasi serta Daftar UI lengkap (MVP, Tahap Lanjutan, dan Pengembangan Masa Depan) |
| 2026-10-08 | 0.4 | Kelompok | Memperjelas implementasi Kode Pengurus: Tahap Awal memakai kode tetap (agar cepat selesai), dengan rencana pengembangan ke kode sekali pakai berbasis database; revisi FR-18, menambah FR-21, dan merevisi Aturan Registrasi |
| 2026-10-09 | 0.5 | Kelompok | Menetapkan aturan event hasil usulan (kuota dan jam kosong, dilengkapi Pengurus lewat Edit Event) dan status event yang dihitung otomatis; disesuaikan dengan ERD baru |
| 2026-10-09 | 0.6 | Kelompok | Menghapus pembagian peran tim dari metadata (dikerjakan bersama); mengonfirmasi Supabase sebagai backend; pembagian paket kerja dipindahkan ke dokumen rencana pengembangan |
| 2026-10-12 | 0.7 | Kelompok | Menindaklanjuti masukan dosen: usulan wajib disertai proposal PDF dan rencana biaya; persetujuan usulan lewat Formulir Persetujuan (menggantikan aturan kuota dan jam kosong); notifikasi dan pengingat naik ke MVP; menambah FR-22 s/d FR-26, layar Formulir Persetujuan dan Pusat Notifikasi masuk Tahap 1; daftar UI menjadi 25 layar; Pusat Notifikasi dan lonceng khusus Anggota |
| 2026-10-13 | 0.8 | Kelompok | Menutup celah alur dokumentasi: menambah titik masuk Dokumentasi di Detail Event (tombol untuk Anggota yang sudah mendaftar, kartu untuk Pengurus) saat event Berlangsung atau Selesai; menambah aturan navigasi per peran; memperjelas bahwa Kode Pengurus diperiksa aplikasi sebelum akun dibuat; menambah catatan pemetaan frame desain ke layar aplikasi |
| 2026-10-27 | 0.9 | Kelompok | Menambah peran Admin yang mempromosikan Anggota menjadi Pengurus dan menurunkannya kembali (menggantikan kode pengurus), atas saran asisten dosen; menghapus FR-18 dan FR-21; merevisi FR-01 dan FR-19; menambah FR-27 s/d FR-29; menambah layar 26 Kelola Pengguna (Tahap 1 menjadi 16 layar, total 26); menambah persona Admin dan aturan promosi |
| 2026-11-13 | 1.0 | Kelompok | Menindaklanjuti review dosen: jabatan panitia event (Ketua, Sekretaris, Bendahara) yang melekat pada event dan wajib terisi, beserta tugasnya di aplikasi (persetujuan foto, realisasi biaya, pengumuman); notifikasi untuk semua peran dan semua jenis (usulan masuk, perubahan event, pengumuman, dan lainnya); pengingat H-2 dan H-1 dari server; ringkasan event di Beranda; ganti password. Menambah FR-30 s/d FR-38, FR-26 digantikan FR-33, layar 27 s/d 30 (Tahap 1 menjadi 20 layar, total 30) |
| 2026-12-06 | 1.1 | Kelompok | Menindaklanjuti revisi hasil demo dosen: auto-generated alamat pada pengisian lokasi & peta (`InputAlamatOtomatis` + `PilihDiPeta` via OpenStreetMap Nominatim forward & reverse geocoding) di Layar 8 dan Layar 11; serta dukungan unggah, peninjauan Ketua, dan tampilan unduh **Laporan Tertulis Kegiatan (PDF)** pada modul dokumentasi (Layar 13, Layar 28, dan Layar 6) |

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
- Pembagian tanggung jawab pelaksanaan event tidak jelas: tidak ada penanggung jawab dokumentasi, biaya, dan informasi kepada peserta
- Perubahan atau pembatalan event, serta pengumuman penting, tidak sampai ke peserta secara terstruktur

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
8. Mendokumentasikan dampak nyata dari setiap event (foto before-after dan laporan tertulis PDF yang ditinjau Ketua, serta estimasi jumlah sampah terkumpul)
9. Membagi tanggung jawab pelaksanaan lewat jabatan panitia per event (Ketua, Sekretaris, Bendahara) yang tugasnya dikerjakan di dalam aplikasi
10. Memastikan semua pihak mendapat kabar yang relevan lewat notifikasi, termasuk perubahan event, pengumuman, dan pengingat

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

### Persona 4 — Panitia Event (Ketua, Sekretaris, Bendahara)

**Nama (contoh):** Sari (Ketua), Ani (Sekretaris), dan Budi (Bendahara) pada event "Bersih Taman" **Kebutuhan:** Menjalankan tugas masing-masing untuk satu event tanpa harus menjadi Pengurus.

**Skenario:** Saat Dimas (Pengurus) membuat event, ia wajib memilih tiga orang sebagai Ketua, Sekretaris, dan Bendahara. Ketiganya menerima notifikasi penunjukan. Dua hari sebelum acara, semua peserta dan panitia menerima pengingat. Di hari pelaksanaan, Ani membuka kartu Tugas Saya di Detail Event dan membuat pengumuman "Bawa botol minum sendiri", sehingga semua peserta menerima notifikasi. Peserta mengunggah foto sebelum dan sesudah. Sari membuka Persetujuan Dokumentasi, menyetujui foto yang layak, dan menolak foto yang buram dengan alasan, sehingga pengunggahnya diberi tahu. Budi mengisi biaya yang benar-benar keluar di Realisasi Biaya, dan Detail Event menampilkan perbandingan rencana dan realisasi. Hak mereka hanya berlaku di event itu: di event lain mereka tetap Anggota biasa.

---

## 4. Ruang Lingkup Proyek

### In Scope (Termasuk dalam pengembangan saat ini)

- Sistem autentikasi dengan tiga peran akun: Anggota, Pengurus, dan Admin (pendaftaran terbuka; semua pendaftar otomatis menjadi Anggota, dan peran Pengurus diberikan oleh Admin)
- Admin dapat melihat daftar pengguna, mencari, dan mengubah peran Anggota menjadi Pengurus atau sebaliknya, dengan konfirmasi dan pencatatan otomatis
- Jabatan panitia per event (Ketua, Sekretaris, Bendahara): wajib terisi tiga orang berbeda, dipilih Pengurus atau Admin saat membuat event atau menyetujui usulan, dan dapat diganti lewat Edit Event
- Tugas jabatan yang dikerjakan di aplikasi: Ketua menyetujui foto dokumentasi, Bendahara mengisi realisasi biaya, Sekretaris membuat pengumuman, dengan Pengurus dan Admin sebagai cadangan
- Pengurus dan Admin dapat membuat event secara langsung, termasuk rencana biaya, sumber dana, panitia, serta pengisian lokasi via saran alamat otomatis (*autocomplete*) maupun pemilihan titik peta (*reverse geocoding*)
- Anggota dapat mengajukan usulan event untuk ditinjau pengurus, dengan proposal PDF wajib, rencana biaya, sumber dana, serta lokasi lewat *autocomplete* alamat maupun peta interaktif (`PilihDiPeta`)
- Pengurus dapat menolak usulan (dengan alasan) atau menyetujuinya lewat Formulir Persetujuan (termasuk memilih panitia)
- Anggota dapat mencari, melihat detail, dan mendaftar (RSVP) ke event; kartu event di Beranda dapat dibuka di tempat ("Lihat detail") dengan peta mini dan tombol Google Maps
- Rencana biaya kegiatan: tiga kategori (Peralatan, Konsumsi, Lain-lain) dengan total otomatis, label sumber dana, dan realisasi biaya yang diisi Bendahara (hanya pencatatan, tanpa transaksi uang)
- Notifikasi dalam aplikasi untuk semua peran: usulan masuk, usulan disetujui atau ditolak, penunjukan panitia, foto menunggu dan hasil tinjauan foto, pengumuman, event dibatalkan atau diundur, dan pengingat
- Pengingat event dari server (H-2 dan H-1) yang muncul di Pusat Notifikasi
- Dokumentasi dampak event: foto before-after dan laporan tertulis kegiatan (PDF maks 5 MB) yang ditinjau Ketua, estimasi jumlah sampah, serta tampilan hasil dokumentasi & laporan PDF disetujui di Detail Event
- Ganti password dari layar Profil

### Out of Scope (Belum termasuk dalam tahap ini)

- Fitur Grup/Komunitas (pembentukan grup resmi, keanggotaan grup)
- Peta titik rawan sampah (pelaporan lokasi kotor secara crowdsourced di luar alur pengajuan event)
- Sistem badge/riwayat kontribusi personal
- Fitur sosial tambahan (komentar, chat antar pengguna, dsb.), termasuk diskusi pada pengumuman
- Pengelolaan uang: pembayaran, donasi, iuran peserta, dan pembukuan kas komunitas (aplikasi hanya mencatat rencana dan realisasi biaya)
- Unggah nota atau bukti pengeluaran oleh Bendahara
- Notifikasi push yang muncul saat aplikasi tertutup (notifikasi muncul di Pusat Notifikasi saat aplikasi dibuka)
- Menunjuk Admin sebagai anggota panitia
- Seleksi/persetujuan/tes untuk pendaftaran Anggota (pendaftaran dibuat terbuka)
- Anggota mengajukan diri menjadi Pengurus lewat aplikasi (Pengurus ditunjuk oleh Admin)
- Pembuatan atau pencabutan peran Admin dari aplikasi (Admin dibuat manual oleh pemilik proyek di dashboard database)
- Tampilan riwayat perubahan peran di aplikasi (perubahan sudah dicatat otomatis di database)
- Notifikasi ke pengguna saat peran akunnya berubah

---

## 5. Fitur Inti yang Wajib Ada (MVP)

1. **Login/Register** — pendaftaran terbuka, semua pendaftar otomatis menjadi Anggota; peran Pengurus diberikan oleh Admin
2. **Buat Event (Pengurus atau Admin)** — judul, lokasi, tanggal, jam, kuota, perlengkapan, rencana biaya, sumber dana, dan tiga jabatan panitia (wajib)
3. **Ajukan Event (Anggota)** — usulan event beserta proposal PDF (wajib), rencana biaya, dan sumber dana
4. **Review Usulan (Pengurus)** — membuka proposal dan rencana biaya, lalu menolak dengan alasan atau menyetujui lewat Formulir Persetujuan, termasuk memilih panitia
5. **Cari & Ikut Event** — daftar event, RSVP, dan ringkasan event langsung di Beranda ("Lihat detail")
6. **Dokumentasi Dampak** — foto before-after dan laporan tertulis kegiatan (PDF) yang disetujui Ketua, tampilan hasilnya di Detail Event, dan estimasi jumlah sampah
7. **Notifikasi & Pengingat** — untuk semua peran, semua jenis, termasuk pengingat H-2 dan H-1
8. **Kelola Peran (Admin)** — mencari pengguna, mempromosikan Anggota menjadi Pengurus atau menurunkannya, dengan konfirmasi
9. **Panitia Event dan Tugasnya** — Ketua menyetujui foto, Bendahara mengisi realisasi biaya, Sekretaris membuat pengumuman
10. **Akun** — ganti password

---

## 6. Functional Requirements

| ID | Functional Requirement | Deskripsi | Aktor | Priority |
| --- | --- | --- | --- | --- |
| FR-01 | Registrasi Akun | User dapat mendaftar dengan nama, email, dan password; semua pendaftar otomatis berperan Anggota | Calon Pengguna | High |
| FR-02 | Login | User dapat masuk ke aplikasi menggunakan email & password | Pengurus, Anggota | High |
| FR-03 | Buat Event Langsung | Pengurus atau Admin dapat membuat event baru (judul, lokasi via autocomplete alamat & peta `PilihDiPeta` dengan koordinat otomatis, tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana, dan tiga jabatan panitia) tanpa perlu persetujuan. Event tidak dapat terbit sebelum ketiga jabatan terisi | Pengurus, Admin | High |
| FR-04 | Ajukan Usulan Event | Anggota dapat mengajukan usulan event baru (judul, lokasi via autocomplete alamat & peta `PilihDiPeta` dengan koordinat otomatis, tanggal, alasan) beserta proposal PDF, rencana biaya, dan sumber dana. Semua isian tersebut wajib | Anggota | High |
| FR-05 | Review Usulan Event | Pengurus dapat melihat daftar usulan masuk, meninjau detailnya, membuka proposal, dan melihat rencana biaya | Pengurus | High |
| FR-06 | Tolak Usulan | Pengurus dapat menolak usulan melalui dialog dengan kolom alasan penolakan yang wajib diisi | Pengurus | High |
| FR-07 | Lihat Status Usulan | Anggota dapat melihat status usulan yang pernah diajukan (Menunggu/Disetujui/Ditolak) beserta alasan penolakan | Anggota | Medium |
| FR-08 | Notifikasi Respons Usulan | Sistem membuat notifikasi untuk pengaju saat usulannya disetujui (disertai catatan pengurus jika ada) atau ditolak (disertai alasan) | Anggota | High |
| FR-09 | Cari & Filter Event | Anggota dapat mencari dan memfilter event berdasarkan lokasi/tanggal | Anggota | High |
| FR-10 | Lihat Detail Event | Pengguna dapat melihat informasi lengkap sebuah event: rencana biaya dan sumber dana, panitia (Ketua, Sekretaris, Bendahara), pengumuman, perbandingan rencana dan realisasi biaya (jika sudah diisi), galeri foto & daftar Laporan Tertulis Kegiatan (PDF) yang berstatus `disetujui` (dapat dibuka/diunduh), penanda "Pengingat aktif" setelah mendaftar, dan kartu "Tugas Saya" bagi pemegang jabatan | Pengurus, Anggota | High |
| FR-11 | RSVP Event | Anggota dapat mendaftar untuk mengikuti event yang tersedia | Anggota | High |
| FR-12 | Pengingat Event | Sistem membuat notifikasi pengingat otomatis dari server: H-2 ("Event akan dilaksanakan 2 hari lagi") dan H-1, untuk peserta yang terdaftar dan panitia, satu kali per orang per event. Muncul di Pusat Notifikasi dan tidak dikirim untuk event yang dibatalkan | Anggota, Pengurus, Admin | High |
| FR-13 | Upload Dokumentasi & Laporan Tertulis | Peserta yang terdaftar atau panitia dapat mengunggah foto sebelum, foto sesudah, dan Laporan Tertulis Kegiatan berformat `.pdf` (maksimal 5 MB). Item berstatus Menunggu sampai ditinjau (FR-32), dapat dibuka/diunduh, dan dapat diunggah ulang jika ditolak; unggahan milik Ketua, Pengurus, dan Admin langsung Disetujui | Anggota, Pengurus, Admin | High |
| FR-14 | Input Estimasi Sampah | Pengurus dapat mencatat estimasi jumlah sampah yang terkumpul | Pengurus | Medium |
| FR-15 | Edit/Batalkan Event | Pengurus dapat mengubah detail event (jam, kuota, rencana biaya, dan panitia) atau membatalkannya. Pembatalan dan perubahan tanggal atau jam otomatis memberi notifikasi ke peserta dan panitia (FR-35) | Pengurus, Admin | Medium |
| FR-16 | Lihat Galeri Dampak | Pengguna dapat melihat dokumentasi before-after dan laporan tertulis PDF dari event yang sudah selesai atau berlangsung. Hanya item yang sudah disetujui yang tampil | Pengurus, Anggota | Low |
| FR-17 | Kelola Profil | User dapat melihat dan mengedit data profil miliknya | Pengurus, Anggota | Low |
| FR-18 | *(Dihapus pada v0.9)* | Kode Pengurus dihapus dan digantikan oleh FR-27 dan FR-28. Nomor ini tidak dipakai lagi | - | - |
| FR-19 | Pembatasan Akses Berdasarkan Peran | Fitur Pengurus (buat event, review dan setujui/tolak usulan, edit/batalkan event, input estimasi sampah, menunjuk panitia) tidak dapat diakses Anggota. Fitur Admin (daftar pengguna dan ubah peran) hanya dapat diakses Admin. Hak jabatan (Ketua, Sekretaris, Bendahara) hanya berlaku pada event tempat ia ditunjuk, dengan Pengurus dan Admin sebagai cadangan. Peran hanya dapat diubah lewat fungsi khusus Admin. Proposal hanya dapat dibuka oleh pengaju dan Pengurus; notifikasi hanya dapat dibaca pemiliknya | Sistem | High |
| FR-20 | Logout | User dapat keluar dari akun dan kembali ke halaman Login | Pengurus, Anggota | Medium |
| FR-21 | *(Dihapus pada v0.9)* | Kode Pengurus sekali pakai dibatalkan karena kode Pengurus dihapus. Nomor ini tidak dipakai lagi | - | - |
| FR-22 | Unggah dan Lihat Proposal | Anggota mengunggah proposal berformat PDF (maksimal 5 MB) saat mengajukan usulan; file ditolak jika bukan PDF atau melebihi batas. Pengaju dan Pengurus dapat membuka proposal tersebut | Anggota, Pengurus | High |
| FR-23 | Rencana Biaya dan Sumber Dana | Pengguna mengisi rencana biaya dalam rupiah untuk tiga kategori (Peralatan, Konsumsi, Lain-lain) dengan total dihitung otomatis, serta memilih satu sumber dana (Kas komunitas, Sponsor, Donasi, Swadaya peserta). Hanya pencatatan, tanpa transaksi uang | Pengurus, Anggota | High |
| FR-24 | Setujui Usulan Lewat Formulir Persetujuan | Saat Pengurus menekan Setujui, muncul Formulir Persetujuan berisi tanggal, jam mulai dan selesai (wajib), kuota (opsional), perlengkapan (opsional), rencana biaya dan sumber dana (terisi dari usulan, bisa diubah), tiga jabatan panitia (wajib), dan catatan untuk pengaju (opsional). Setelah disimpan, usulan berstatus Disetujui dan event terbit | Pengurus, Admin | High |
| FR-25 | Pusat Notifikasi | Semua pengguna dapat melihat daftar notifikasinya, melihat penanda belum dibaca (lencana pada ikon lonceng), menandai sebagai sudah dibaca, dan membuka layar terkait | Anggota, Pengurus, Admin | High |
| FR-26 | *(Dihapus pada v1.0)* | Realisasi biaya digantikan oleh FR-33. Nomor ini tidak dipakai lagi | - | - |
| FR-27 | Kelola Pengguna | Admin dapat melihat daftar pengguna (nama, email, peran, tanggal bergabung) dan mencari berdasarkan nama atau email. Email hanya terlihat oleh Admin | Admin | High |
| FR-28 | Ubah Peran | Admin dapat mengubah peran Anggota menjadi Pengurus (promosi) dan Pengurus menjadi Anggota (penurunan) setelah konfirmasi, tanpa pengguna membuat akun baru. Admin tidak dapat mengubah perannya sendiri maupun peran Admin lain | Admin | High |
| FR-29 | Pencatatan Perubahan Peran | Setiap perubahan peran dicatat otomatis oleh sistem (siapa mengubah siapa, dari peran apa ke peran apa, kapan). Tampilan riwayat belum termasuk tahap ini | Sistem | Medium |
| FR-30 | Jabatan Panitia Event | Setiap event memiliki tiga jabatan wajib, yaitu Ketua, Sekretaris, dan Bendahara, masing-masing satu orang berbeda dari Anggota atau Pengurus (Admin tidak ditunjuk). Jabatan melekat pada event, bukan peran akun. Penunjukan dilakukan Pengurus atau Admin saat membuat event (FR-03) atau menyetujui usulan (FR-24), dan yang ditunjuk menerima notifikasi | Pengurus, Admin | High |
| FR-31 | Ganti Panitia | Pengurus atau Admin dapat mengganti pemegang jabatan lewat Edit Event. Ketiga jabatan tetap terisi, dan yang ditunjuk maupun yang digantikan menerima notifikasi | Pengurus, Admin | Medium |
| FR-32 | Persetujuan Dokumentasi | Ketua event meninjau foto maupun laporan tertulis PDF berstatus Menunggu (termasuk membuka/mengunduh berkas PDF): menyetujui, atau menolak dengan alasan wajib melalui mekanisme persetujuan yang sama (`tinjau_foto`). Pengunggah diberi tahu, dan berkas yang ditolak dapat diganti sehingga kembali berstatus Menunggu. Ketua diberi notifikasi saat ada item menunggu. Pengurus dan Admin sebagai cadangan | Ketua, Pengurus, Admin | High |
| FR-33 | Realisasi Biaya | Bendahara event mengisi biaya yang benar-benar keluar per kategori (Peralatan, Konsumsi, Lain-lain) beserta catatan, setelah event dimulai. Detail Event menampilkan rencana dibanding realisasi dan selisihnya. Pengurus dan Admin sebagai cadangan. Menggantikan FR-26 | Bendahara, Pengurus, Admin | High |
| FR-34 | Pengumuman Event | Sekretaris event menulis pengumuman (judul dan isi). Semua peserta dan panitia menerima notifikasi, dan pengumuman tampil di Detail Event. Pengurus dan Admin sebagai cadangan | Sekretaris, Pengurus, Admin | High |
| FR-35 | Notifikasi Perubahan Event | Saat event dibatalkan, atau tanggal atau jamnya berubah (diundur), sistem otomatis memberi notifikasi ke peserta dan panitia | Sistem | High |
| FR-36 | Notifikasi Usulan Masuk | Saat Anggota mengirim usulan, semua Pengurus dan Admin menerima notifikasi | Sistem | High |
| FR-37 | Ringkasan Event di Beranda | Kartu event di Beranda dapat dibuka di tempat lewat penanda "Lihat detail", menampilkan deskripsi, tanggal dan jam, kuota, panitia, peta mini, dan tombol Buka di Google Maps, tanpa pindah halaman | Pengurus, Anggota, Admin | High |
| FR-38 | Ganti Password | Pengguna dapat mengganti password dengan memasukkan password saat ini, password baru, dan ulangi password baru | Pengurus, Anggota, Admin | Medium |

*Catatan: Admin memiliki seluruh kemampuan Pengurus, sehingga baris yang menyebut Pengurus sebagai aktor juga berlaku untuk Admin.*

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

| Aksi | Anggota | Pengurus | Admin |
| --- | --- | --- | --- |
| Lihat, cari, dan filter event | Ya | Ya | Ya |
| RSVP event | Ya | Ya | Ya |
| Ajukan usulan event (dengan proposal PDF dan rencana biaya) | Ya | Tidak perlu (langsung membuat event) | Tidak perlu |
| Buka proposal | Hanya proposal miliknya | Semua proposal | Semua proposal |
| Buat event langsung | Tidak | Ya | Ya |
| Tolak usulan atau setujui lewat Formulir Persetujuan | Tidak | Ya | Ya |
| Edit atau batalkan event (termasuk rencana biaya) | Tidak | Ya | Ya |
| Upload foto before-after & laporan tertulis (PDF) | Ya (jika sudah RSVP atau panitia event itu) | Ya | Ya |
| Input estimasi sampah | Tidak | Ya | Ya |
| Lihat dan tandai dibaca notifikasi | Ya (hanya miliknya) | Ya (hanya miliknya) | Ya (hanya miliknya) |
| Lihat daftar pengguna (termasuk email) | Tidak | Tidak | Ya |
| Ubah peran Anggota dan Pengurus | Tidak | Tidak | Ya |
| Menunjuk atau mengganti panitia event | Tidak | Ya | Ya |
| Tinjau dokumentasi (foto & laporan PDF) | Hanya Ketua event itu | Ya (cadangan) | Ya (cadangan) |
| Isi realisasi biaya | Hanya Bendahara event itu | Ya (cadangan) | Ya (cadangan) |
| Buat pengumuman event | Hanya Sekretaris event itu | Ya (cadangan) | Ya (cadangan) |
| Ganti password sendiri | Ya | Ya | Ya |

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

### Aturan Jabatan Panitia Event

- Jabatan: **Ketua, Sekretaris, Bendahara**. Jabatan **melekat pada satu event**, bukan peran akun. Seseorang bisa menjadi Ketua di satu event dan Anggota biasa di event lain.
- **Wajib terisi**: setiap event harus memiliki ketiga jabatan, diisi tiga orang berbeda (satu orang satu jabatan per event).
- Yang boleh ditunjuk: Anggota dan Pengurus. Admin tidak ditunjuk sebagai panitia.
- Yang menunjuk: Pengurus atau Admin, saat membuat event (layar 8) atau menyetujui usulan (layar 14). Penggantian lewat Edit Event, dan ketiga jabatan tetap harus terisi.
- Pemilih orang menampilkan nama dan peran saja, tanpa email.
- Orang yang ditunjuk dan yang digantikan menerima notifikasi.
- Hak jabatan berlaku **hanya di event itu dan hanya untuk tugasnya**. Hak tidak berhenti saat event selesai, karena persetujuan foto dan realisasi biaya sering dikerjakan setelah acara.
- Perubahan peran akun (promosi atau penurunan) tidak mengubah jabatan di event.
- Panitia boleh mengunggah dokumentasi tanpa mendaftar (RSVP).

### Tugas Jabatan di Aplikasi

Dibuka dari kartu **"Tugas Saya"** di Detail Event, yang hanya tampil bagi pemegang jabatan di event itu (dan bagi Pengurus serta Admin sebagai cadangan).

| Jabatan | Tugas di aplikasi | Layar | Hasil nyata |
| --- | --- | --- | --- |
| Ketua | Meninjau foto before-after dan laporan tertulis (PDF) yang diunggah peserta/panitia: buka pratinjau foto atau PDF, setujui, atau tolak dengan alasan wajib | 28 Persetujuan Dokumentasi | Foto & laporan disetujui tampil di Detail Event. Item ditolak membuat pengunggah menerima notifikasi berisi alasan dan dapat mengganti berkasnya |
| Bendahara | Mengisi biaya yang benar-benar keluar per kategori dan catatan, setelah event dimulai | 29 Realisasi Biaya | Detail Event menampilkan rencana dibanding realisasi dan selisihnya, terlihat semua peserta |
| Sekretaris | Menulis pengumuman (judul dan isi) untuk peserta event | 30 Buat Pengumuman | Semua peserta dan panitia menerima notifikasi, dan pengumuman tertulis di Detail Event |

Pengurus dan Admin dapat mengerjakan ketiga tugas itu sebagai cadangan jika pemegang jabatan tidak aktif.

### Aturan Dokumentasi

- Foto before-after (`sebelum`, `sesudah`) maupun **Laporan Tertulis Kegiatan** (`laporan`, berformat `.pdf` maks 5 MB) yang diunggah peserta/panitia berstatus **Menunggu**, lalu menjadi **Disetujui** atau **Ditolak** oleh Ketua (cadangan: Pengurus dan Admin).
- Unggahan milik Ketua, Pengurus, dan Admin langsung Disetujui.
- Item yang belum disetujui hanya terlihat oleh pengunggah, Ketua, Pengurus, dan Admin. Detail Event hanya menampilkan foto dan laporan tertulis PDF yang sudah **Disetujui**.
- Item yang ditolak disertai alasan wajib. Pengunggah dapat mengganti berkas (foto atau PDF), dan statusnya kembali Menunggu.
- Keterbatasan yang diterima: berkas belum disetujui secara teknis dapat dibuka pengguna login yang mengetahui lokasi berkasnya. Yang disembunyikan adalah daftarnya.

### Aturan Notifikasi dan Pengingat

Pusat Notifikasi dan ikon lonceng berlaku untuk **semua peran**.

| Jenis notifikasi | Penerima |
| --- | --- |
| Usulan masuk | Semua Pengurus dan Admin |
| Usulan disetujui atau ditolak (dengan catatan atau alasan) | Pengaju |
| Ditunjuk sebagai panitia, atau jabatan diganti | Orang yang bersangkutan |
| Foto menunggu persetujuan | Ketua event |
| Foto disetujui atau ditolak (dengan alasan) | Pengunggah |
| Pengumuman | Peserta dan panitia event, kecuali penulisnya |
| Event dibatalkan, atau tanggal atau jam berubah | Peserta dan panitia event, kecuali yang mengubahnya |
| Pengingat H-2 dan H-1 | Peserta yang terdaftar dan panitia event |

- **Pengingat dibuat oleh server**: pemeriksaan harian (pukul 08.00 WIB) membuat notifikasi untuk event yang tanggalnya dua hari lagi (H-2) dan besok (H-1). Setiap orang menerima satu kali per event per jenis, dan event yang dibatalkan tidak mendapat pengingat.
- Penjadwal harian memerlukan ekstensi penjadwalan di Supabase. Jika tidak tersedia, pemeriksaan dijalankan manual lewat satu perintah database, misalnya saat demo.
- Keterbatasan yang diterima: notifikasi hanya terlihat saat aplikasi dibuka (bukan push).

### Aturan Ringkasan Event, Peta, dan Pengisian Alamat

- Kartu event di Beranda memiliki penanda "Lihat detail" yang membuka panel ringkasan di tempat: deskripsi, tanggal dan jam, kuota, panitia, dan peta mini.
- Peta mini memakai OpenStreetMap dan menampilkan pin pada koordinat event. Tombol "Buka di Google Maps" membuka lokasi yang sama di Google Maps.
- Jika event tidak memiliki koordinat, ringkasan hanya menampilkan alamat dan tombol pencarian di Google Maps.
- Pada **Form Buat/Edit Event (Layar 8)** dan **Form Ajukan Usulan (Layar 11)**, kolom lokasi mendukung:
  1. **Saran alamat otomatis (*autocomplete* forward geocoding)** melalui OpenStreetMap Nominatim saat mengetik minimal 3 karakter (debounce 500 ms), yang langsung mengisi teks alamat dan koordinat `lat`/`lng` saat saran dipilih.
  2. **Pemilih titik peta (`PilihDiPeta`)** yang memusatkan peta pada koordinat aktif (jika sudah ada) dan melakukan **deteksi alamat otomatis (*reverse geocoding*)** saat titik pada peta diketuk/digeser, sehingga mengisi kolom lokasi secara otomatis namun tetap dapat diedit manual (misalnya menambahkan patokan titik kumpul).

### Status Data

- **Status Event:** Akan Datang → Berlangsung → Selesai (atau Dibatalkan)
- **Status Usulan:** Menunggu → Disetujui / Ditolak
- Status event ditentukan otomatis dari tanggal dan jam; yang disimpan secara eksplisit hanya status Dibatalkan.
- Upload dokumentasi hanya dapat dilakukan saat event berstatus Berlangsung atau Selesai (tidak untuk event Dibatalkan), oleh peserta yang sudah mendaftar atau panitia event itu. Pintu masuknya ada di Detail Event: Anggota yang sudah mendaftar melihat tombol "Unggah Dokumentasi", Pengurus melihat kartu "Dokumentasi" dengan tombol yang sama.
- **Status Foto:** Menunggu → Disetujui / Ditolak.

### Navigasi Bawah per Peran

- **Anggota:** Beranda, Event, Usulan (Usulan Saya), Profil.
- **Pengurus:** Beranda, Event, Usulan Masuk, Profil.
- **Admin:** sama dengan Pengurus. Layar Profil Admin menampilkan kartu "Kelola Pengguna" yang membuka layar 26.
- Layar yang dipakai kedua peran (Daftar Event, Profil) menampilkan navigasi sesuai peran pengguna yang sedang masuk.
- Ikon lonceng notifikasi tampil di Beranda untuk semua peran.

---

## 8. Daftar UI / Screen Lengkap

Total: **30 screen**, dibagi menjadi 3 tahap. Hanya Tahap 1 (20 screen) yang wajib untuk dikerjakan sekarang. Nomor 26 sampai 30 sengaja diletakkan di urutan terakhir agar nomor layar lain tidak bergeser.

*Catatan: desain di Stitch berjumlah sekitar 38 frame sebelum layar 27 sampai 30 karena memuat varian peran dan kondisi (kosong, memuat, error, dialog). Di kode, varian itu digabung menjadi satu layar per baris di bawah ini. Pemetaannya ada di dokumen rencana pengembangan.*

### Tahap 1 — MVP (20 screen, wajib dikerjakan)

| # | Nama UI | Akses | Fungsi | FR Terkait |
| --- | --- | --- | --- | --- |
| 1 | Splash Screen | Semua | Loading awal, cek status login lalu arahkan ke Beranda atau Login | — |
| 2 | Login | Semua | Masuk dengan email & password | FR-02 |
| 3 | Register | Semua | Daftar akun (nama, email, password). Semua akun baru menjadi Anggota | FR-01 |
| 4 | Beranda | Anggota, Pengurus, Admin | Event terdekat dan berikutnya. Tiap kartu event punya penanda "Lihat detail" yang membuka ringkasan di tempat (deskripsi, tanggal dan jam, kuota, panitia, peta mini, tombol Buka di Google Maps). Tombol aksi cepat menyesuaikan peran ("Buat Event" untuk Pengurus dan Admin, "Ajukan Event" untuk Anggota). Ikon lonceng dengan lencana notifikasi untuk semua peran | FR-19, FR-25, FR-37 |
| 5 | Daftar Event (Cari & Filter) | Pengurus, Anggota | List event, pencarian, filter lokasi/tanggal | FR-09 |
| 6 | Detail Event | Pengurus, Anggota | Info lengkap event, panitia, pengumuman, rencana biaya beserta realisasinya, daftar peserta, tombol RSVP (Anggota) atau Edit/Batalkan (Pengurus), penanda "Pengingat aktif" setelah mendaftar, serta hasil dokumentasi disetujui (galeri foto before-after dan daftar Laporan Tertulis Kegiatan PDF yang dapat dibuka/diunduh). Kartu "Tugas Saya" bagi pemegang jabatan (membuka layar 28, 29, atau 30). Saat event Berlangsung atau Selesai: tombol "Unggah Dokumentasi" untuk Anggota yang sudah mendaftar atau panitia, kartu "Dokumentasi" untuk Pengurus | FR-10, FR-11, FR-12, FR-13, FR-15, FR-16, FR-23, FR-30, FR-33, FR-34 |
| 7 | Profil | Pengurus, Anggota, Admin | Lihat/edit data diri, tampil peran, tautan "Ganti Password" ke layar 27, tombol Logout. Khusus Admin: kartu "Kelola Pengguna" yang membuka layar 26 | FR-17, FR-20, FR-27, FR-38 |
| 8 | Form Buat Event | Pengurus, Admin | Buat event baru dengan pengisian lokasi otomatis (autocomplete alamat & pilih titik di peta dengan *reverse geocoding*), rencana biaya, sumber dana, dan bagian Panitia (pemilih Ketua, Sekretaris, Bendahara, wajib). Dipakai ulang sebagai mode Edit Event, termasuk mengganti panitia | FR-03, FR-15, FR-23, FR-30, FR-31 |
| 9 | Daftar Usulan Masuk | Pengurus | List usulan event dari anggota | FR-05 |
| 10 | Detail Usulan (Setujui/Tolak) | Pengurus | Review satu usulan: kartu proposal (lihat/unduh), rencana biaya, sumber dana. Tombol Tolak membuka dialog alasan, tombol Setujui membuka Formulir Persetujuan | FR-05, FR-06, FR-22 |
| 11 | Form Ajukan Usulan Event | Anggota | Isi usulan dengan lokasi otomatis (autocomplete alamat & pilih titik di peta dengan *reverse geocoding*), unggah proposal PDF, isi rencana biaya dan sumber dana, lalu kirim ke pengurus | FR-04, FR-22, FR-23 |
| 12 | Status Usulan Saya | Anggota | List usulan yang pernah diajukan beserta statusnya dan alasan penolakan | FR-07 |
| 13 | Upload Dokumentasi Event | Pengurus, Anggota | Upload foto before-after dan **Laporan Tertulis Kegiatan (PDF maks 5 MB)**; seluruh item tampil beserta statusnya (Menunggu, Disetujui, Ditolak beserta alasan), tombol "Lihat / Unduh PDF" untuk berkas PDF, dan tombol unggah ulang jika ditolak; estimasi sampah hanya untuk Pengurus. Dibuka dari Detail Event (layar 6) saat event Berlangsung atau Selesai | FR-13, FR-14, FR-32 |
| 14 | Formulir Persetujuan Usulan | Pengurus, Admin | Tanggal, jam mulai dan selesai, kuota, perlengkapan, rencana biaya, sumber dana, bagian Panitia (wajib), dan catatan untuk pengaju; tombol "Setujui dan Terbitkan Event" | FR-24, FR-23, FR-30 |
| 15 | Pusat Notifikasi | Anggota, Pengurus, Admin | Daftar notifikasi semua jenis (lihat Aturan Notifikasi), penanda belum dibaca, tandai dibaca. Setiap baris membuka layar terkait | FR-08, FR-12, FR-25, FR-35, FR-36 |
| 26 | Kelola Pengguna | Admin | Daftar pengguna (nama, email, peran, tanggal bergabung), pencarian, filter peran, dan tombol ubah peran dengan dialog konfirmasi. Dibuka dari Profil Admin | FR-27, FR-28 |
| 27 | Ganti Password | Semua | Password saat ini, password baru, ulangi password baru. Dibuka dari Profil | FR-38 |
| 28 | Persetujuan Dokumentasi | Ketua (cadangan: Pengurus, Admin) | Daftar foto dan Laporan Tertulis (PDF) pada satu event dengan pratinjau foto atau kartu dokumen PDF + tombol "Buka / Unduh PDF"; tombol Setujui, dan tombol Tolak yang membuka dialog alasan wajib. Dibuka dari kartu Tugas Saya | FR-32 |
| 29 | Realisasi Biaya | Bendahara (cadangan: Pengurus, Admin) | Rencana dan realisasi per kategori berdampingan, isian realisasi, catatan, selisih otomatis, tombol Simpan. Dibuka dari kartu Tugas Saya | FR-33 |
| 30 | Buat Pengumuman | Sekretaris (cadangan: Pengurus, Admin) | Judul dan isi pengumuman, tombol Kirim, dan daftar pengumuman sebelumnya. Dibuka dari kartu Tugas Saya | FR-34 |

### Tahap 2 — Pelengkap (2 screen, dikerjakan jika MVP sudah stabil)

| # | Nama UI | Akses | Fungsi | FR Terkait |
| --- | --- | --- | --- | --- |
| 16 | Galeri Dampak | Pengurus, Anggota | Kumpulan foto before-after yang sudah disetujui dan data sampah dari event yang selesai | FR-16 |
| 17 | Lupa Password | Semua | Reset password lewat email | — |

### Tahap 3 — Pengembangan Masa Depan (8 screen, saat ini Out of Scope)

| # | Nama UI | Fungsi | Fitur Induk |
| --- | --- | --- | --- |
| 18 | Daftar Grup/Komunitas | List grup yang tersedia | Grup/Komunitas |
| 19 | Detail Grup | Info grup, anggota, dan event grup | Grup/Komunitas |
| 20 | Buat Grup | Form membuat grup baru | Grup/Komunitas |
| 21 | Peta Titik Rawan Sampah | Peta titik kotor hasil laporan pengguna beserta statusnya | Peta Titik Rawan |
| 22 | Form Lapor Titik Kotor | Tandai lokasi di peta, isi deskripsi dan foto | Peta Titik Rawan |
| 23 | Detail Titik Rawan | Info titik, status (Perlu Aksi / Terjadwal / Sudah Dibersihkan) | Peta Titik Rawan |
| 24 | Riwayat Kontribusi & Badge | Riwayat event dan badge non-kompetitif | Badge Kontribusi |
| 25 | Peta Event | Tampilan event dalam bentuk pin di peta | Peta Titik Rawan |

### Komponen & State Penting (bukan screen terpisah)

Bagian ini dicatat agar tidak terlupa saat desain dan coding.

| Komponen/State | Dipakai di | Keterangan |
| --- | --- | --- |
| Dialog Tolak Usulan (kolom alasan) | Screen 10 | Pop-up input alasan saat Pengurus menolak |
| Dialog/umpan balik sukses persetujuan | Screen 14 | Pesan bahwa usulan disetujui, event terbit, dan pengaju akan diberi tahu |
| Dialog Konfirmasi Batalkan Event | Screen 6 | Konfirmasi sebelum event dibatalkan |
| Komponen Rencana Biaya (3 kategori, total otomatis, sumber dana) | Screen 8, 11, 14; tampilan baca di 6 dan 10 | Satu komponen bersama untuk mengisi dan menampilkan rencana biaya |
| Kartu Proposal (nama file, tombol lihat/unduh) | Screen 10; pemilih file di screen 11 | Pratinjau dan akses file PDF |
| Error unggah proposal | Screen 11 | Pesan saat file bukan PDF atau melebihi 5 MB |
| Daftar Peserta Event | Screen 6 | Bagian di dalam Detail Event |
| Penanda "Pengingat aktif" | Screen 6 | Muncul setelah anggota mendaftar |
| Mode Edit Event | Screen 8 | Form yang sama dengan Buat Event, field terisi data lama |
| Badge status (Akan Datang/Berlangsung/Selesai/Dibatalkan, Menunggu/Disetujui/Ditolak) | Screen 5, 6, 9, 12 | Label berwarna pada kartu/detail |
| Lencana notifikasi pada ikon lonceng | Screen 4 (versi Anggota) | Penanda jumlah notifikasi belum dibaca |
| Empty State | Screen 5, 9, 12, 15, 26, 28, 30 | Tampilan saat belum ada data (belum ada event/usulan/notifikasi, atau pencarian pengguna tanpa hasil) |
| Dialog Konfirmasi Ubah Peran | Screen 26 | Konfirmasi sebelum promosi atau penurunan, menyebut nama pengguna dan peran barunya |
| Kartu "Kelola Pengguna" | Screen 7 (khusus Admin) | Pintu masuk ke layar 26, tidak terlihat oleh Anggota dan Pengurus |
| Pemilih Panitia | Screen 8, 14 | Lembar bawah dengan pencarian nama, menampilkan nama dan peran (tanpa email), dipakai untuk memilih Ketua, Sekretaris, dan Bendahara |
| Kartu "Tugas Saya" | Screen 6 | Tampil hanya bagi pemegang jabatan (dan cadangan), membuka layar 28, 29, atau 30 sesuai jabatan |
| Panel Ringkasan Event dan Peta Mini | Screen 4 | Panel yang membuka di tempat dari "Lihat detail", berisi peta mini dan tombol Buka di Google Maps |
| Dialog Tolak Dokumentasi (alasan wajib) | Screen 28 | Pop-up alasan saat Ketua menolak foto atau laporan tertulis PDF |
| Input Alamat Autocomplete & Pemilih Peta (`InputAlamatOtomatis` + `PilihDiPeta`) | Screen 8, 11 | Saran alamat otomatis saat mengetik (`cariAlamat`) serta deteksi alamat otomatis saat memilih titik pada peta (`reverseGeocode`) yang mengisi teks lokasi beserta koordinat `lat`/`lng` |
| Kartu Laporan Tertulis (PDF) & Pratinjau Unduh | Screen 6, 13, 28 | Kartu berkas PDF maksimal 5 MB dengan tombol lihat/unduh via signed URL (`url_launcher`) |
| Perbandingan Rencana dan Realisasi Biaya | Screen 6, 29 | Dua kolom dengan selisih otomatis |
| Daftar Pengumuman | Screen 6, 30 | Daftar pengumuman terbaru pada event |
| Loading & Error State | Semua screen | Indikator memuat dan pesan gagal koneksi |
| Validasi Form | Screen 3, 8, 11, 14 | Pesan error untuk field kosong atau tidak valid |