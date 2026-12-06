-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 7: LAPORAN TERTULIS (PDF) PADA DOKUMENTASI
-- Migrasi untuk database yang SUDAH menjalankan bagian 01 sampai 06.
-- Jalankan satu kali di Supabase: SQL Editor > New query > tempel > Run.
-- Seluruh skrip dijalankan sebagai satu kesatuan: jika ada yang gagal,
-- tidak ada perubahan yang tersimpan.
-- =====================================================================
begin;

-- ---------------------------------------------------------------------
-- 1. Perluas constraint jenis pada public.dokumentasi
--    Mendukung 'sebelum', 'sesudah', dan 'laporan' (Laporan Tertulis PDF)
-- ---------------------------------------------------------------------
do $$
declare
  r record;
begin
  for r in
    select conname from pg_constraint
    where conrelid = 'public.dokumentasi'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%jenis%'
  loop
    execute format('alter table public.dokumentasi drop constraint %I', r.conname);
  end loop;
end $$;

alter table public.dokumentasi
  add constraint dokumentasi_jenis_check
  check (jenis in ('sebelum', 'sesudah', 'laporan'));

-- ---------------------------------------------------------------------
-- 2. Izinkan unggahan berkas PDF pada bucket privat `dokumentasi`
--    Batas ukuran tetap 5 MB (5242880 byte)
-- ---------------------------------------------------------------------
update storage.buckets
set allowed_mime_types = array[
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/pdf'
]
where id = 'dokumentasi';

commit;
