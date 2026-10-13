-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 3: ATURAN AKSES (Row Level Security)
-- Jalankan SETELAH bagian 2. Inilah yang menegakkan perbedaan Anggota dan Pengurus.
-- =====================================================================

alter table public.profiles       enable row level security;
alter table public.kode_pengurus  enable row level security;
alter table public.usulan_event   enable row level security;
alter table public.event          enable row level security;
alter table public.partisipasi    enable row level security;
alter table public.dokumentasi    enable row level security;
alter table public.notifikasi     enable row level security;

-- PROFILES: semua pengguna login boleh melihat nama. Ubah hanya diri sendiri,
-- dan hanya kolom nama_lengkap (peran tidak bisa diubah dari aplikasi).
create policy profiles_lihat on public.profiles
  for select to authenticated using (true);
create policy profiles_ubah_sendiri on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
revoke update on public.profiles from authenticated;
grant update (nama_lengkap) on public.profiles to authenticated;

-- KODE_PENGURUS: tidak ada akses langsung dari aplikasi
revoke all on public.kode_pengurus from anon, authenticated;

-- USULAN_EVENT: pengaju melihat usulannya sendiri, Pengurus melihat semua.
-- Anggota boleh membuat usulan. Perubahan status hanya lewat fungsi setujui dan tolak.
create policy usulan_lihat on public.usulan_event
  for select to authenticated using (pengaju_id = auth.uid() or public.is_pengurus());
create policy usulan_buat on public.usulan_event
  for insert to authenticated
  with check (
    pengaju_id = auth.uid()
    and public.my_role() = 'anggota'
    and status = 'menunggu'
    and ditinjau_oleh is null
    and alasan_penolakan is null
    and catatan_persetujuan is null
  );

-- EVENT: semua pengguna login melihat. Hanya Pengurus yang membuat dan mengubah.
-- Event dari usulan hanya dibuat lewat fungsi setujui_usulan.
create policy event_lihat on public.event
  for select to authenticated using (true);
create policy event_buat on public.event
  for insert to authenticated
  with check (public.is_pengurus() and dibuat_oleh = auth.uid() and usulan_id is null);
create policy event_ubah on public.event
  for update to authenticated
  using (public.is_pengurus()) with check (public.is_pengurus());

-- PARTISIPASI: daftar atas nama sendiri, hanya jika event belum dibatalkan,
-- belum selesai, dan kuota belum penuh. Waktu dihitung dengan zona Asia/Jakarta.
create policy partisipasi_lihat on public.partisipasi
  for select to authenticated using (true);
create policy partisipasi_daftar on public.partisipasi
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.event e
      where e.id = event_id
        and e.dibatalkan = false
        and (e.tanggal + e.jam_selesai) > (now() at time zone 'Asia/Jakarta')
        and (e.kuota is null
             or (select count(*) from public.partisipasi p where p.event_id = e.id) < e.kuota)
    )
  );

-- DOKUMENTASI: unggah atas nama sendiri, hanya jika sudah terdaftar (atau Pengurus)
-- dan event sudah dimulai serta tidak dibatalkan.
create policy dokumentasi_lihat on public.dokumentasi
  for select to authenticated using (true);
create policy dokumentasi_unggah on public.dokumentasi
  for insert to authenticated
  with check (
    diunggah_oleh = auth.uid()
    and (
      public.is_pengurus()
      or exists (select 1 from public.partisipasi p where p.event_id = dokumentasi.event_id and p.user_id = auth.uid())
    )
    and exists (
      select 1 from public.event e
      where e.id = dokumentasi.event_id
        and e.dibatalkan = false
        and (e.tanggal + e.jam_mulai) <= (now() at time zone 'Asia/Jakarta')
    )
  );
create policy dokumentasi_ganti on public.dokumentasi
  for update to authenticated using (diunggah_oleh = auth.uid()) with check (diunggah_oleh = auth.uid());
create policy dokumentasi_hapus on public.dokumentasi
  for delete to authenticated using (diunggah_oleh = auth.uid());

-- NOTIFIKASI: hanya milik sendiri. Yang boleh diubah hanya kolom dibaca.
-- Pembuatan notifikasi hanya lewat fungsi database.
create policy notifikasi_lihat on public.notifikasi
  for select to authenticated using (user_id = auth.uid());
create policy notifikasi_tandai_dibaca on public.notifikasi
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke update on public.notifikasi from authenticated;
grant update (dibaca) on public.notifikasi to authenticated;
