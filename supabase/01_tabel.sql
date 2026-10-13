-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 1: TABEL
-- Jalankan di Supabase: SQL Editor > New query > tempel > Run
-- Aman dijalankan sekali. Kalau perlu mengulang dari awal, hapus tabelnya dulu.
-- =====================================================================

-- PROFILES: data pengguna. Email dan password disimpan oleh sistem login Supabase.
create table public.profiles (
  id           uuid primary key references auth.users(id) on delete cascade,
  nama_lengkap text not null,
  role         text not null default 'anggota' check (role in ('anggota', 'pengurus')),
  dibuat_pada  timestamptz not null default now()
);

-- KODE_PENGURUS: kode untuk menjadi Pengurus (kode tetap sekarang, kode sekali pakai nanti)
create table public.kode_pengurus (
  id           uuid primary key default gen_random_uuid(),
  kode         text not null unique,
  sekali_pakai boolean not null default false,
  status       text not null default 'belum_dipakai' check (status in ('belum_dipakai', 'sudah_dipakai')),
  dipakai_oleh uuid references public.profiles(id) on delete set null,
  dipakai_pada timestamptz,
  dibuat_pada  timestamptz not null default now()
);

-- USULAN_EVENT: usulan event dari Anggota
create table public.usulan_event (
  id                  uuid primary key default gen_random_uuid(),
  pengaju_id          uuid not null references public.profiles(id) on delete cascade,
  judul               text not null,
  lokasi_teks         text not null,
  lat                 double precision,
  lng                 double precision,
  tanggal_diusulkan   date not null,
  alasan              text not null,
  proposal_path       text not null,
  proposal_nama_file  text not null,
  biaya_peralatan     integer not null default 0 check (biaya_peralatan >= 0),
  biaya_konsumsi      integer not null default 0 check (biaya_konsumsi >= 0),
  biaya_lainnya       integer not null default 0 check (biaya_lainnya >= 0),
  sumber_dana         text not null check (sumber_dana in ('kas_komunitas', 'sponsor', 'donasi', 'swadaya')),
  status              text not null default 'menunggu' check (status in ('menunggu', 'disetujui', 'ditolak')),
  alasan_penolakan    text,
  catatan_persetujuan text,
  ditinjau_oleh       uuid references public.profiles(id) on delete set null,
  ditinjau_pada       timestamptz,
  dibuat_pada         timestamptz not null default now(),
  constraint alasan_wajib_jika_ditolak
    check (status <> 'ditolak' or length(trim(coalesce(alasan_penolakan, ''))) > 0)
);

-- EVENT: event bersih-bersih
create table public.event (
  id                 uuid primary key default gen_random_uuid(),
  dibuat_oleh        uuid not null references public.profiles(id) on delete restrict,
  usulan_id          uuid unique references public.usulan_event(id) on delete set null,
  judul              text not null,
  deskripsi          text not null default '',
  lokasi_teks        text not null,
  lat                double precision,
  lng                double precision,
  tanggal            date not null,
  jam_mulai          time not null,
  jam_selesai        time not null,
  kuota              integer check (kuota is null or kuota > 0),
  perlengkapan       text,
  biaya_peralatan    integer not null default 0 check (biaya_peralatan >= 0),
  biaya_konsumsi     integer not null default 0 check (biaya_konsumsi >= 0),
  biaya_lainnya      integer not null default 0 check (biaya_lainnya >= 0),
  sumber_dana        text not null check (sumber_dana in ('kas_komunitas', 'sponsor', 'donasi', 'swadaya')),
  dibatalkan         boolean not null default false,
  estimasi_sampah_kg double precision check (estimasi_sampah_kg is null or estimasi_sampah_kg >= 0),
  dibuat_pada        timestamptz not null default now(),
  diubah_pada        timestamptz not null default now(),
  constraint jam_selesai_setelah_mulai check (jam_selesai > jam_mulai)
);

-- PARTISIPASI: RSVP anggota ke event
create table public.partisipasi (
  id          uuid primary key default gen_random_uuid(),
  event_id    uuid not null references public.event(id) on delete cascade,
  user_id     uuid not null references public.profiles(id) on delete cascade,
  dibuat_pada timestamptz not null default now(),
  unique (event_id, user_id)
);

-- DOKUMENTASI: foto sebelum dan sesudah, satu foto per jenis per orang per event
create table public.dokumentasi (
  id            uuid primary key default gen_random_uuid(),
  event_id      uuid not null references public.event(id) on delete cascade,
  diunggah_oleh uuid not null references public.profiles(id) on delete cascade,
  jenis         text not null check (jenis in ('sebelum', 'sesudah')),
  foto_url      text not null,
  dibuat_pada   timestamptz not null default now(),
  unique (event_id, diunggah_oleh, jenis)
);

-- NOTIFIKASI: untuk Pusat Notifikasi (dibuat otomatis oleh fungsi database)
create table public.notifikasi (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  jenis       text not null check (jenis in ('usulan_disetujui', 'usulan_ditolak')),
  judul       text not null,
  isi         text not null default '',
  usulan_id   uuid references public.usulan_event(id) on delete set null,
  event_id    uuid references public.event(id) on delete set null,
  dibaca      boolean not null default false,
  dibuat_pada timestamptz not null default now()
);

-- Indeks agar daftar cepat dibuka
create index on public.usulan_event (pengaju_id);
create index on public.usulan_event (status);
create index on public.event (tanggal);
create index on public.partisipasi (event_id);
create index on public.dokumentasi (event_id);
create index on public.notifikasi (user_id, dibaca);

-- Mengisi diubah_pada otomatis saat event diubah
create function public.set_diubah_pada()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.diubah_pada := now();
  return new;
end;
$$;

create trigger event_set_diubah_pada
before update on public.event
for each row execute function public.set_diubah_pada();
