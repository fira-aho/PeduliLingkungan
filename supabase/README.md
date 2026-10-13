# Skrip SQL Supabase

Skrip untuk membuat ulang database proyek Peduli Lingkungan. Jalankan di Supabase: SQL Editor, New query, tempel isi berkas, lalu Run. Jalankan **berurutan**:

1. `01_tabel.sql`: tabel dan indeks
2. `02_fungsi.sql`: fungsi dan pemicu (peran pengguna, setujui dan tolak usulan)
3. `03_aturan_akses.sql`: aturan akses per peran (Row Level Security)
4. `04_storage_dan_data_awal.sql`: bucket penyimpanan dan kode pengurus

Catatan:

- Sebelum menjalankan nomor 04, ganti `GANTI-DENGAN-KODE-RAHASIAMU` dengan kode pengurus pilihan. **Jangan menulis kode asli di repo ini.**
- Jika muncul peringatan RLS saat menjalankan nomor 01, pilih **Run and enable RLS**.
- Skema mengikuti `docs/erd-peduli-lingkungan.md`. Jika skema diubah, perbarui berkas ini dan ERD bersamaan.
