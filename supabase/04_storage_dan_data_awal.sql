-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 4: PENYIMPANAN FILE DAN KODE PENGURUS
-- Jalankan SETELAH bagian 3.
-- =====================================================================

-- Bucket privat. Batas ukuran dan jenis file ditegakkan oleh Supabase.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('proposal',    'proposal',    false, 5242880, array['application/pdf']),
  ('dokumentasi', 'dokumentasi', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- PROPOSAL: alamat file harus diawali id pengguna, contoh: <id-pengguna>/<nama-file>.pdf
create policy proposal_unggah on storage.objects
  for insert to authenticated
  with check (bucket_id = 'proposal' and (storage.foldername(name))[1] = auth.uid()::text);
create policy proposal_buka on storage.objects
  for select to authenticated
  using (bucket_id = 'proposal' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_pengurus()));
create policy proposal_hapus on storage.objects
  for delete to authenticated
  using (bucket_id = 'proposal' and (storage.foldername(name))[1] = auth.uid()::text);

-- DOKUMENTASI: alamat file harus berpola <id-event>/<id-pengguna>/<sebelum atau sesudah>.jpg
create policy dokumentasi_file_unggah on storage.objects
  for insert to authenticated
  with check (bucket_id = 'dokumentasi' and (storage.foldername(name))[2] = auth.uid()::text);
create policy dokumentasi_file_buka on storage.objects
  for select to authenticated
  using (bucket_id = 'dokumentasi');
create policy dokumentasi_file_ganti on storage.objects
  for update to authenticated
  using (bucket_id = 'dokumentasi' and (storage.foldername(name))[2] = auth.uid()::text);
create policy dokumentasi_file_hapus on storage.objects
  for delete to authenticated
  using (bucket_id = 'dokumentasi' and (storage.foldername(name))[2] = auth.uid()::text);

-- KODE PENGURUS TETAP (Tahap Awal, FR-18).
-- GANTI teks 'GANTI-DENGAN-KODE-RAHASIAMU' dengan kode pilihanmu SEBELUM menjalankan.
-- Jangan tulis kode aslinya di GitHub atau di dokumen yang dibagikan.
insert into public.kode_pengurus (kode, sekali_pakai)
values ('GANTI-DENGAN-KODE-RAHASIAMU', false);
