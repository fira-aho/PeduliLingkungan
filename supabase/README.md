# Skrip SQL Supabase

Skrip untuk membuat dan memperbarui database proyek Peduli Lingkungan. Jalankan di Supabase: SQL Editor, New query, tempel isi berkas, lalu Run. Jalankan **berurutan**:

1. `01_tabel.sql`: tabel dan indeks
2. `02_fungsi.sql`: fungsi dan pemicu (setujui dan tolak usulan)
3. `03_aturan_akses.sql`: aturan akses per peran (Row Level Security)
4. `04_storage_dan_data_awal.sql`: bucket penyimpanan dan kode pengurus lama
5. `05_admin_menggantikan_kode.sql`: **peran Admin**, menggantikan kode pengurus (membuang tabel dan fungsi kode, menambah `ubah_peran`, `daftar_pengguna`, dan `riwayat_peran`)

Catatan:

- Database yang sudah menjalankan 01 sampai 04 cukup menjalankan **05** saja.
- Database baru dari nol: jalankan 01 sampai 05 berurutan. Berkas 04 masih membuat satu kode pengurus yang langsung dibuang oleh 05. Ganti `GANTI-DENGAN-KODE-RAHASIAMU` di 04 dengan teks apa saja, karena kode itu tidak dipakai lagi. **Jangan menulis kode asli di repo ini.**
- Jika muncul peringatan RLS saat menjalankan nomor 01, pilih **Run and enable RLS**.
- **Admin pertama** dibuat manual setelah menjalankan 05 (petunjuk di akhir berkas 05). Admin tidak bisa dibuat dari aplikasi.
- Skema mengikuti `docs/erd-peduli-lingkungan.md`. Jika skema diubah, perbarui berkas SQL dan ERD bersamaan.
