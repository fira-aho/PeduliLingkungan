-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 5: PERAN ADMIN (MENGGANTIKAN KODE PENGURUS)
-- Migrasi untuk database yang SUDAH menjalankan bagian 01 sampai 04.
-- Jalankan satu kali di Supabase: SQL Editor > New query > tempel > Run.
-- Seluruh skrip dijalankan sebagai satu kesatuan: jika ada yang gagal,
-- tidak ada perubahan yang tersimpan.
-- =====================================================================
begin;

-- 1. Tambah peran 'admin' pada daftar peran yang diizinkan
do $$
declare
  r record;
begin
  for r in
    select conname from pg_constraint
    where conrelid = 'public.profiles'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%role%'
  loop
    execute format('alter table public.profiles drop constraint %I', r.conname);
  end loop;
end $$;

alter table public.profiles
  add constraint profiles_role_check check (role in ('anggota', 'pengurus', 'admin'));

-- 2. Semua aturan akses "Pengurus" kini juga berlaku untuk Admin.
--    Fungsi ini sudah dipakai oleh aturan akses dan fungsi setujui/tolak usulan.
create or replace function public.is_pengurus()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select role in ('pengurus', 'admin') from public.profiles where id = auth.uid()), false);
$$;

create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select role = 'admin' from public.profiles where id = auth.uid()), false);
$$;

-- 3. Pendaftaran: semua akun baru menjadi Anggota. Peran tidak pernah diambil dari kiriman aplikasi.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, nama_lengkap, role)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'nama_lengkap'), ''), 'Pengguna'),
    'anggota'
  );
  return new;
end;
$$;

-- 4. Buang fitur kode pengurus
drop function if exists public.cek_kode_pengurus(text);
drop table if exists public.kode_pengurus;

-- 5. Catatan perubahan peran (hanya bisa dibaca Admin, hanya diisi oleh fungsi ubah_peran)
create table public.riwayat_peran (
  id          uuid primary key default gen_random_uuid(),
  admin_id    uuid references public.profiles(id) on delete set null,
  user_id     uuid references public.profiles(id) on delete set null,
  dari_peran  text not null check (dari_peran in ('anggota', 'pengurus', 'admin')),
  ke_peran    text not null check (ke_peran in ('anggota', 'pengurus', 'admin')),
  dibuat_pada timestamptz not null default now()
);
create index on public.riwayat_peran (user_id);

alter table public.riwayat_peran enable row level security;
create policy riwayat_peran_lihat_admin on public.riwayat_peran
  for select to authenticated using (public.is_admin());
revoke all on public.riwayat_peran from anon;
revoke insert, update, delete on public.riwayat_peran from authenticated;

-- 6. Daftar pengguna untuk Admin (satu-satunya jalan melihat email pengguna lain)
create function public.daftar_pengguna()
returns table (
  id           uuid,
  nama_lengkap text,
  email        text,
  role         text,
  dibuat_pada  timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Hanya Admin yang boleh melihat daftar pengguna';
  end if;

  return query
    select p.id, p.nama_lengkap, u.email::text, p.role, p.dibuat_pada
    from public.profiles p
    join auth.users u on u.id = p.id
    order by p.dibuat_pada desc;
end;
$$;

-- 7. Ubah peran: hanya Admin, hanya antara anggota dan pengurus
create function public.ubah_peran(p_user_id uuid, p_peran_baru text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_lama text;
begin
  if not public.is_admin() then
    raise exception 'Hanya Admin yang boleh mengubah peran';
  end if;
  if p_peran_baru not in ('anggota', 'pengurus') then
    raise exception 'Peran baru harus anggota atau pengurus';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'Admin tidak dapat mengubah perannya sendiri';
  end if;

  select role into v_lama from public.profiles where id = p_user_id for update;
  if not found then
    raise exception 'Pengguna tidak ditemukan';
  end if;
  if v_lama = 'admin' then
    raise exception 'Peran Admin tidak dapat diubah dari aplikasi';
  end if;
  if v_lama = p_peran_baru then
    raise exception 'Pengguna sudah berperan %', p_peran_baru;
  end if;

  update public.profiles set role = p_peran_baru where id = p_user_id;

  insert into public.riwayat_peran (admin_id, user_id, dari_peran, ke_peran)
  values (auth.uid(), p_user_id, v_lama, p_peran_baru);
end;
$$;

revoke execute on function public.daftar_pengguna() from public, anon;
revoke execute on function public.ubah_peran(uuid, text) from public, anon;
grant execute on function public.daftar_pengguna() to authenticated;
grant execute on function public.ubah_peran(uuid, text) to authenticated;

commit;

-- =====================================================================
-- LANGKAH MANUAL SETELAH MENJALANKAN SKRIP DI ATAS (jalankan terpisah)
-- Menjadikan akunmu Admin pertama. Ganti ID-AKUNMU dengan id akunmu:
--   select id, nama_lengkap, role from public.profiles;
--   update public.profiles set role = 'admin' where id = 'ID-AKUNMU';
-- Admin hanya bisa dibuat dengan cara ini (lewat dashboard), bukan dari aplikasi.
-- =====================================================================