-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 6: PANITIA EVENT, TUGAS JABATAN, DAN NOTIFIKASI
-- Migrasi untuk database yang SUDAH menjalankan bagian 01 sampai 05.
-- Jalankan satu kali di Supabase: SQL Editor > New query > tempel > Run.
-- Seluruh skrip dijalankan sebagai satu kesatuan: jika ada yang gagal,
-- tidak ada perubahan yang tersimpan.
--
-- PERHATIAN UNTUK TIM APLIKASI:
--  * Event tidak lagi dibuat dengan insert langsung ke tabel event.
--    Gunakan fungsi buat_event (panitia wajib).
--  * Fungsi setujui_usulan berganti tanda tangan (tambah tiga parameter panitia).
-- =====================================================================
begin;

-- ---------------------------------------------------------------------
-- 1. Jenis notifikasi yang diizinkan diperluas
-- ---------------------------------------------------------------------
do $$
declare
  r record;
begin
  for r in
    select conname from pg_constraint
    where conrelid = 'public.notifikasi'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%jenis%'
  loop
    execute format('alter table public.notifikasi drop constraint %I', r.conname);
  end loop;
end $$;

alter table public.notifikasi
  add constraint notifikasi_jenis_check check (jenis in (
    'usulan_masuk', 'usulan_disetujui', 'usulan_ditolak',
    'ditunjuk_panitia', 'panitia_diganti',
    'foto_menunggu', 'foto_disetujui', 'foto_ditolak',
    'pengumuman', 'event_dibatalkan', 'event_diundur',
    'pengingat_h2', 'pengingat_h1'
  ));

-- Pengingat hanya sekali per orang per event per jenis
create unique index notifikasi_pengingat_unik
  on public.notifikasi (user_id, event_id, jenis)
  where jenis in ('pengingat_h2', 'pengingat_h1');

-- ---------------------------------------------------------------------
-- 2. Tabel panitia event (jabatan melekat pada event, bukan peran akun)
-- ---------------------------------------------------------------------
create table public.panitia_event (
  event_id     uuid not null references public.event(id) on delete cascade,
  jabatan      text not null check (jabatan in ('ketua', 'sekretaris', 'bendahara')),
  user_id      uuid not null references public.profiles(id) on delete restrict,
  ditunjuk_oleh uuid references public.profiles(id) on delete set null,
  dibuat_pada  timestamptz not null default now(),
  primary key (event_id, jabatan),
  unique (event_id, user_id)
);
create index on public.panitia_event (user_id);

alter table public.panitia_event enable row level security;
create policy panitia_lihat on public.panitia_event
  for select to authenticated using (true);
revoke insert, update, delete on public.panitia_event from anon, authenticated;
revoke all on public.panitia_event from anon;

-- Pengumuman dari Sekretaris
create table public.pengumuman_event (
  id          uuid primary key default gen_random_uuid(),
  event_id    uuid not null references public.event(id) on delete cascade,
  penulis_id  uuid references public.profiles(id) on delete set null,
  judul       text not null check (length(trim(judul)) > 0),
  isi         text not null check (length(trim(isi)) > 0),
  dibuat_pada timestamptz not null default now()
);
create index on public.pengumuman_event (event_id, dibuat_pada desc);

alter table public.pengumuman_event enable row level security;
create policy pengumuman_lihat on public.pengumuman_event
  for select to authenticated using (true);
revoke insert, update, delete on public.pengumuman_event from anon, authenticated;
revoke all on public.pengumuman_event from anon;

-- ---------------------------------------------------------------------
-- 3. Realisasi biaya (diisi Bendahara) dan status foto dokumentasi
-- ---------------------------------------------------------------------
alter table public.event
  add column realisasi_peralatan   integer check (realisasi_peralatan is null or realisasi_peralatan >= 0),
  add column realisasi_konsumsi    integer check (realisasi_konsumsi is null or realisasi_konsumsi >= 0),
  add column realisasi_lainnya     integer check (realisasi_lainnya is null or realisasi_lainnya >= 0),
  add column realisasi_catatan     text,
  add column realisasi_diisi_oleh  uuid references public.profiles(id) on delete set null,
  add column realisasi_diisi_pada  timestamptz;

alter table public.dokumentasi
  add column status           text not null default 'menunggu' check (status in ('menunggu', 'disetujui', 'ditolak')),
  add column alasan_penolakan text,
  add column ditinjau_oleh    uuid references public.profiles(id) on delete set null,
  add column ditinjau_pada    timestamptz;

-- Foto yang sudah ada sebelum migrasi dianggap sudah disetujui
update public.dokumentasi set status = 'disetujui', ditinjau_pada = now();

alter table public.dokumentasi
  add constraint alasan_wajib_jika_foto_ditolak
  check (status <> 'ditolak' or length(trim(coalesce(alasan_penolakan, ''))) > 0);

-- ---------------------------------------------------------------------
-- 4. Fungsi bantu pengecekan jabatan
-- ---------------------------------------------------------------------
create function public.is_panitia(p_event_id uuid, p_jabatan text default null)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.panitia_event
    where event_id = p_event_id
      and user_id = auth.uid()
      and (p_jabatan is null or jabatan = p_jabatan)
  );
$$;

-- ---------------------------------------------------------------------
-- 5. Penetapan panitia (internal): tiga jabatan wajib, tiga orang berbeda
-- ---------------------------------------------------------------------
create function public._set_panitia(
  p_event_id uuid, p_ketua uuid, p_sekretaris uuid, p_bendahara uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_lama  jsonb;
  v_judul text;
  r       record;
begin
  if p_ketua is null or p_sekretaris is null or p_bendahara is null then
    raise exception 'Ketiga jabatan panitia (Ketua, Sekretaris, Bendahara) wajib diisi';
  end if;
  if p_ketua = p_sekretaris or p_ketua = p_bendahara or p_sekretaris = p_bendahara then
    raise exception 'Satu orang hanya boleh memegang satu jabatan';
  end if;
  if (select count(*) from public.profiles
      where id in (p_ketua, p_sekretaris, p_bendahara)
        and role in ('anggota', 'pengurus')) <> 3 then
    raise exception 'Panitia harus berasal dari Anggota atau Pengurus yang terdaftar';
  end if;

  select judul into v_judul from public.event where id = p_event_id;
  select coalesce(jsonb_object_agg(jabatan, user_id), '{}'::jsonb)
    into v_lama from public.panitia_event where event_id = p_event_id;

  delete from public.panitia_event where event_id = p_event_id;
  insert into public.panitia_event (event_id, jabatan, user_id, ditunjuk_oleh)
  values (p_event_id, 'ketua', p_ketua, auth.uid()),
         (p_event_id, 'sekretaris', p_sekretaris, auth.uid()),
         (p_event_id, 'bendahara', p_bendahara, auth.uid());

  for r in
    select * from (values ('ketua', p_ketua), ('sekretaris', p_sekretaris), ('bendahara', p_bendahara))
      as t(jabatan, user_id)
  loop
    if (v_lama ->> r.jabatan) is distinct from r.user_id::text then
      insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
      values (r.user_id, 'ditunjuk_panitia', 'Kamu ditunjuk sebagai panitia',
              'Kamu ditunjuk sebagai ' || initcap(r.jabatan) || ' di event "' || v_judul || '".', p_event_id);
      if (v_lama ->> r.jabatan) is not null then
        insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
        values ((v_lama ->> r.jabatan)::uuid, 'panitia_diganti', 'Jabatan panitia diganti',
                'Jabatanmu sebagai ' || initcap(r.jabatan) || ' di event "' || v_judul || '" telah diganti.', p_event_id);
      end if;
    end if;
  end loop;
end;
$$;

-- ---------------------------------------------------------------------
-- 6. Buat event langsung (menggantikan insert langsung ke tabel event)
-- ---------------------------------------------------------------------
drop policy event_buat on public.event;
revoke insert on public.event from anon, authenticated;

create function public.buat_event(
  p_judul            text,
  p_deskripsi        text,
  p_lokasi_teks      text,
  p_lat              double precision,
  p_lng              double precision,
  p_tanggal          date,
  p_jam_mulai        time,
  p_jam_selesai      time,
  p_kuota            integer,
  p_perlengkapan     text,
  p_biaya_peralatan  integer,
  p_biaya_konsumsi   integer,
  p_biaya_lainnya    integer,
  p_sumber_dana      text,
  p_ketua            uuid,
  p_sekretaris       uuid,
  p_bendahara        uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if not public.is_pengurus() then
    raise exception 'Hanya Pengurus atau Admin yang boleh membuat event';
  end if;

  insert into public.event (
    dibuat_oleh, judul, deskripsi, lokasi_teks, lat, lng, tanggal, jam_mulai, jam_selesai,
    kuota, perlengkapan, biaya_peralatan, biaya_konsumsi, biaya_lainnya, sumber_dana
  )
  values (
    auth.uid(), p_judul, coalesce(p_deskripsi, ''), p_lokasi_teks, p_lat, p_lng, p_tanggal, p_jam_mulai, p_jam_selesai,
    p_kuota, p_perlengkapan, coalesce(p_biaya_peralatan, 0), coalesce(p_biaya_konsumsi, 0), coalesce(p_biaya_lainnya, 0), p_sumber_dana
  )
  returning id into v_id;

  perform public._set_panitia(v_id, p_ketua, p_sekretaris, p_bendahara);
  return v_id;
end;
$$;

-- Ganti atau tetapkan panitia pada event yang sudah ada (selalu ketiga jabatan sekaligus)
create function public.tetapkan_panitia(
  p_event_id uuid, p_ketua uuid, p_sekretaris uuid, p_bendahara uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_pengurus() then
    raise exception 'Hanya Pengurus atau Admin yang boleh menetapkan panitia';
  end if;
  if not exists (select 1 from public.event where id = p_event_id) then
    raise exception 'Event tidak ditemukan';
  end if;
  perform public._set_panitia(p_event_id, p_ketua, p_sekretaris, p_bendahara);
end;
$$;

-- ---------------------------------------------------------------------
-- 7. Setujui usulan: kini menyertakan panitia (tanda tangan berubah)
-- ---------------------------------------------------------------------
drop function public.setujui_usulan(uuid, date, time, time, integer, text, integer, integer, integer, text, text);

create function public.setujui_usulan(
  p_usulan_id        uuid,
  p_tanggal          date,
  p_jam_mulai        time,
  p_jam_selesai      time,
  p_kuota            integer,
  p_perlengkapan     text,
  p_biaya_peralatan  integer,
  p_biaya_konsumsi   integer,
  p_biaya_lainnya    integer,
  p_sumber_dana      text,
  p_catatan          text,
  p_ketua            uuid,
  p_sekretaris       uuid,
  p_bendahara        uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_usulan   public.usulan_event;
  v_event_id uuid;
  v_catatan  text := nullif(trim(coalesce(p_catatan, '')), '');
begin
  if not public.is_pengurus() then
    raise exception 'Hanya Pengurus yang boleh menyetujui usulan';
  end if;

  select * into v_usulan from public.usulan_event where id = p_usulan_id for update;
  if not found then
    raise exception 'Usulan tidak ditemukan';
  end if;
  if v_usulan.status <> 'menunggu' then
    raise exception 'Usulan ini sudah diputuskan';
  end if;

  update public.usulan_event
  set status = 'disetujui',
      catatan_persetujuan = v_catatan,
      ditinjau_oleh = auth.uid(),
      ditinjau_pada = now()
  where id = p_usulan_id;

  insert into public.event (
    dibuat_oleh, usulan_id, judul, deskripsi, lokasi_teks, lat, lng,
    tanggal, jam_mulai, jam_selesai, kuota, perlengkapan,
    biaya_peralatan, biaya_konsumsi, biaya_lainnya, sumber_dana
  )
  values (
    auth.uid(), p_usulan_id, v_usulan.judul, v_usulan.alasan, v_usulan.lokasi_teks, v_usulan.lat, v_usulan.lng,
    p_tanggal, p_jam_mulai, p_jam_selesai, p_kuota, p_perlengkapan,
    p_biaya_peralatan, p_biaya_konsumsi, p_biaya_lainnya, p_sumber_dana
  )
  returning id into v_event_id;

  perform public._set_panitia(v_event_id, p_ketua, p_sekretaris, p_bendahara);

  insert into public.notifikasi (user_id, jenis, judul, isi, usulan_id, event_id)
  values (v_usulan.pengaju_id, 'usulan_disetujui', 'Usulanmu disetujui',
          case when v_catatan is null then 'Event sudah terbit.' else 'Catatan: ' || v_catatan end,
          p_usulan_id, v_event_id);

  return v_event_id;
end;
$$;

-- ---------------------------------------------------------------------
-- 8. Dokumentasi: persetujuan foto oleh Ketua (cadangan: Pengurus dan Admin)
-- ---------------------------------------------------------------------
-- Pengunggah hanya boleh mengganti berkas foto. Status diatur server.
revoke update on public.dokumentasi from authenticated;
grant update (foto_url) on public.dokumentasi to authenticated;

drop policy dokumentasi_lihat on public.dokumentasi;
create policy dokumentasi_lihat on public.dokumentasi
  for select to authenticated
  using (
    status = 'disetujui'
    or diunggah_oleh = auth.uid()
    or public.is_pengurus()
    or public.is_panitia(event_id, 'ketua')
  );

drop policy dokumentasi_unggah on public.dokumentasi;
create policy dokumentasi_unggah on public.dokumentasi
  for insert to authenticated
  with check (
    diunggah_oleh = auth.uid()
    and (
      public.is_pengurus()
      or public.is_panitia(event_id)
      or exists (select 1 from public.partisipasi p where p.event_id = dokumentasi.event_id and p.user_id = auth.uid())
    )
    and exists (
      select 1 from public.event e
      where e.id = dokumentasi.event_id
        and e.dibatalkan = false
        and (e.tanggal + e.jam_mulai) <= (now() at time zone 'Asia/Jakarta')
    )
  );

-- Status ditentukan server: foto Ketua, Pengurus, dan Admin langsung disetujui, selain itu menunggu
create function public.dokumentasi_atur_status()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.foto_url is not distinct from old.foto_url then
    return new;
  end if;

  if public.is_pengurus() or public.is_panitia(new.event_id, 'ketua') then
    new.status := 'disetujui';
    new.ditinjau_oleh := auth.uid();
    new.ditinjau_pada := now();
  else
    new.status := 'menunggu';
    new.ditinjau_oleh := null;
    new.ditinjau_pada := null;
  end if;
  new.alasan_penolakan := null;
  return new;
end;
$$;

create trigger dokumentasi_atur_status_ins
before insert on public.dokumentasi
for each row execute function public.dokumentasi_atur_status();
create trigger dokumentasi_atur_status_upd
before update on public.dokumentasi
for each row execute function public.dokumentasi_atur_status();

-- Ketua diberi tahu saat ada foto menunggu
create function public.dokumentasi_beri_tahu_ketua()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ketua uuid;
  v_judul text;
begin
  if new.status <> 'menunggu' then
    return new;
  end if;
  select user_id into v_ketua from public.panitia_event where event_id = new.event_id and jabatan = 'ketua';
  select judul into v_judul from public.event where id = new.event_id;
  if v_ketua is not null and v_ketua <> new.diunggah_oleh then
    insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
    values (v_ketua, 'foto_menunggu', 'Ada foto menunggu persetujuanmu',
            'Foto baru di event "' || v_judul || '" menunggu ditinjau.', new.event_id);
  end if;
  return new;
end;
$$;

create trigger dokumentasi_beri_tahu_ketua_ins
after insert on public.dokumentasi
for each row execute function public.dokumentasi_beri_tahu_ketua();
create trigger dokumentasi_beri_tahu_ketua_upd
after update of foto_url on public.dokumentasi
for each row execute function public.dokumentasi_beri_tahu_ketua();

create function public.tinjau_foto(p_dokumentasi_id uuid, p_setuju boolean, p_alasan text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_foto  public.dokumentasi;
  v_judul text;
begin
  select * into v_foto from public.dokumentasi where id = p_dokumentasi_id for update;
  if not found then
    raise exception 'Foto tidak ditemukan';
  end if;
  if not (public.is_pengurus() or public.is_panitia(v_foto.event_id, 'ketua')) then
    raise exception 'Hanya Ketua event ini (atau Pengurus dan Admin sebagai cadangan) yang boleh meninjau foto';
  end if;
  if v_foto.status <> 'menunggu' then
    raise exception 'Foto ini sudah ditinjau';
  end if;
  if not p_setuju and length(trim(coalesce(p_alasan, ''))) = 0 then
    raise exception 'Alasan penolakan wajib diisi';
  end if;

  update public.dokumentasi
  set status = case when p_setuju then 'disetujui' else 'ditolak' end,
      alasan_penolakan = case when p_setuju then null else trim(p_alasan) end,
      ditinjau_oleh = auth.uid(),
      ditinjau_pada = now()
  where id = p_dokumentasi_id;

  select judul into v_judul from public.event where id = v_foto.event_id;
  insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
  values (
    v_foto.diunggah_oleh,
    case when p_setuju then 'foto_disetujui' else 'foto_ditolak' end,
    case when p_setuju then 'Fotomu disetujui' else 'Fotomu ditolak' end,
    case when p_setuju then 'Foto di event "' || v_judul || '" disetujui.'
         else 'Foto di event "' || v_judul || '" ditolak. Alasan: ' || trim(p_alasan) end,
    v_foto.event_id
  );
end;
$$;

-- ---------------------------------------------------------------------
-- 9. Realisasi biaya (Bendahara, cadangan Pengurus dan Admin)
-- ---------------------------------------------------------------------
create function public.simpan_realisasi_biaya(
  p_event_id   uuid,
  p_peralatan  integer,
  p_konsumsi   integer,
  p_lainnya    integer,
  p_catatan    text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event public.event;
begin
  select * into v_event from public.event where id = p_event_id for update;
  if not found then
    raise exception 'Event tidak ditemukan';
  end if;
  if not (public.is_pengurus() or public.is_panitia(p_event_id, 'bendahara')) then
    raise exception 'Hanya Bendahara event ini (atau Pengurus dan Admin sebagai cadangan) yang boleh mengisi realisasi biaya';
  end if;
  if v_event.dibatalkan then
    raise exception 'Event ini dibatalkan';
  end if;
  if (v_event.tanggal + v_event.jam_mulai) > (now() at time zone 'Asia/Jakarta') then
    raise exception 'Realisasi biaya baru bisa diisi setelah event dimulai';
  end if;
  if p_peralatan is null or p_konsumsi is null or p_lainnya is null
     or p_peralatan < 0 or p_konsumsi < 0 or p_lainnya < 0 then
    raise exception 'Jumlah biaya harus diisi dan tidak boleh negatif';
  end if;

  update public.event
  set realisasi_peralatan = p_peralatan,
      realisasi_konsumsi = p_konsumsi,
      realisasi_lainnya = p_lainnya,
      realisasi_catatan = nullif(trim(coalesce(p_catatan, '')), ''),
      realisasi_diisi_oleh = auth.uid(),
      realisasi_diisi_pada = now()
  where id = p_event_id;
end;
$$;

-- ---------------------------------------------------------------------
-- 10. Pengumuman (Sekretaris, cadangan Pengurus dan Admin)
-- ---------------------------------------------------------------------
create function public.kirim_pengumuman(p_event_id uuid, p_judul text, p_isi text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event public.event;
  v_id    uuid;
begin
  select * into v_event from public.event where id = p_event_id;
  if not found then
    raise exception 'Event tidak ditemukan';
  end if;
  if not (public.is_pengurus() or public.is_panitia(p_event_id, 'sekretaris')) then
    raise exception 'Hanya Sekretaris event ini (atau Pengurus dan Admin sebagai cadangan) yang boleh membuat pengumuman';
  end if;
  if v_event.dibatalkan then
    raise exception 'Event ini dibatalkan';
  end if;
  if length(trim(coalesce(p_judul, ''))) = 0 or length(trim(coalesce(p_isi, ''))) = 0 then
    raise exception 'Judul dan isi pengumuman wajib diisi';
  end if;

  insert into public.pengumuman_event (event_id, penulis_id, judul, isi)
  values (p_event_id, auth.uid(), trim(p_judul), trim(p_isi))
  returning id into v_id;

  insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
  select distinct u.user_id, 'pengumuman', 'Pengumuman: ' || v_event.judul, trim(p_judul), p_event_id
  from (
    select user_id from public.partisipasi where event_id = p_event_id
    union
    select user_id from public.panitia_event where event_id = p_event_id
  ) u
  where u.user_id <> auth.uid();

  return v_id;
end;
$$;

-- ---------------------------------------------------------------------
-- 11. Notifikasi otomatis: usulan masuk, event dibatalkan, dan jadwal berubah
-- ---------------------------------------------------------------------
create function public.usulan_beri_tahu_pengurus()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_nama text;
begin
  select nama_lengkap into v_nama from public.profiles where id = new.pengaju_id;
  insert into public.notifikasi (user_id, jenis, judul, isi, usulan_id)
  select p.id, 'usulan_masuk', 'Usulan baru masuk',
         coalesce(v_nama, 'Seorang anggota') || ' mengusulkan: ' || new.judul, new.id
  from public.profiles p
  where p.role in ('pengurus', 'admin');
  return new;
end;
$$;

create trigger usulan_beri_tahu_pengurus
after insert on public.usulan_event
for each row execute function public.usulan_beri_tahu_pengurus();

create function public.event_beri_tahu_perubahan()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_jenis text;
  v_judul text;
  v_isi   text;
begin
  if old.dibatalkan = false and new.dibatalkan = true then
    v_jenis := 'event_dibatalkan';
    v_judul := 'Event dibatalkan';
    v_isi := 'Event "' || new.judul || '" dibatalkan.';
  elsif new.dibatalkan = false
        and (new.tanggal <> old.tanggal or new.jam_mulai <> old.jam_mulai or new.jam_selesai <> old.jam_selesai) then
    v_jenis := 'event_diundur';
    v_judul := 'Jadwal event berubah';
    v_isi := 'Event "' || new.judul || '" kini berlangsung pada ' || to_char(new.tanggal, 'DD/MM/YYYY')
             || ' pukul ' || to_char(new.jam_mulai, 'HH24:MI') || '.';
  else
    return new;
  end if;

  insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
  select distinct u.user_id, v_jenis, v_judul, v_isi, new.id
  from (
    select user_id from public.partisipasi where event_id = new.id
    union
    select user_id from public.panitia_event where event_id = new.id
  ) u
  where u.user_id is distinct from auth.uid();

  return new;
end;
$$;

create trigger event_beri_tahu_perubahan
after update on public.event
for each row execute function public.event_beri_tahu_perubahan();

-- ---------------------------------------------------------------------
-- 12. Pengingat event (H-2 dan H-1) untuk peserta dan panitia
--     Dijalankan harian oleh penjadwal, atau manual saat demo:
--     select public.kirim_pengingat();
-- ---------------------------------------------------------------------
create function public.kirim_pengingat()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_hari_ini date := (now() at time zone 'Asia/Jakarta')::date;
  v_total    integer := 0;
  v_n        integer;
begin
  insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
  select distinct u.user_id, 'pengingat_h2', 'Pengingat event',
         'Event "' || e.judul || '" akan dilaksanakan 2 hari lagi (' || to_char(e.tanggal, 'DD/MM/YYYY') || ').', e.id
  from public.event e
  join (
    select event_id, user_id from public.partisipasi
    union
    select event_id, user_id from public.panitia_event
  ) u on u.event_id = e.id
  where e.dibatalkan = false and e.tanggal = v_hari_ini + 2
  on conflict do nothing;
  get diagnostics v_n = row_count;
  v_total := v_total + v_n;

  insert into public.notifikasi (user_id, jenis, judul, isi, event_id)
  select distinct u.user_id, 'pengingat_h1', 'Pengingat event',
         'Event "' || e.judul || '" akan dilaksanakan besok (' || to_char(e.tanggal, 'DD/MM/YYYY') || ').', e.id
  from public.event e
  join (
    select event_id, user_id from public.partisipasi
    union
    select event_id, user_id from public.panitia_event
  ) u on u.event_id = e.id
  where e.dibatalkan = false and e.tanggal = v_hari_ini + 1
  on conflict do nothing;
  get diagnostics v_n = row_count;
  v_total := v_total + v_n;

  return v_total;
end;
$$;

-- ---------------------------------------------------------------------
-- 13. Hak menjalankan fungsi
-- ---------------------------------------------------------------------
revoke execute on function public._set_panitia(uuid, uuid, uuid, uuid) from public, anon, authenticated;
revoke execute on function public.kirim_pengingat() from public, anon, authenticated;
revoke execute on function public.buat_event(text, text, text, double precision, double precision, date, time, time, integer, text, integer, integer, integer, text, uuid, uuid, uuid) from public, anon;
revoke execute on function public.tetapkan_panitia(uuid, uuid, uuid, uuid) from public, anon;
revoke execute on function public.setujui_usulan(uuid, date, time, time, integer, text, integer, integer, integer, text, text, uuid, uuid, uuid) from public, anon;
revoke execute on function public.tinjau_foto(uuid, boolean, text) from public, anon;
revoke execute on function public.simpan_realisasi_biaya(uuid, integer, integer, integer, text) from public, anon;
revoke execute on function public.kirim_pengumuman(uuid, text, text) from public, anon;
revoke execute on function public.is_panitia(uuid, text) from public, anon;

grant execute on function public.buat_event(text, text, text, double precision, double precision, date, time, time, integer, text, integer, integer, integer, text, uuid, uuid, uuid) to authenticated;
grant execute on function public.tetapkan_panitia(uuid, uuid, uuid, uuid) to authenticated;
grant execute on function public.setujui_usulan(uuid, date, time, time, integer, text, integer, integer, integer, text, text, uuid, uuid, uuid) to authenticated;
grant execute on function public.tinjau_foto(uuid, boolean, text) to authenticated;
grant execute on function public.simpan_realisasi_biaya(uuid, integer, integer, integer, text) to authenticated;
grant execute on function public.kirim_pengumuman(uuid, text, text) to authenticated;
grant execute on function public.is_panitia(uuid, text) to authenticated;

commit;

-- =====================================================================
-- LANGKAH OPSIONAL SETELAH MENJALANKAN SKRIP DI ATAS (jalankan terpisah)
-- Penjadwal harian untuk pengingat (butuh ekstensi pg_cron aktif di Supabase:
-- Database > Extensions). 01.00 UTC sama dengan 08.00 WIB:
--   select cron.schedule('pengingat-event', '0 1 * * *', 'select public.kirim_pengingat()');
-- Jika pg_cron tidak tersedia, jalankan manual saat demo:
--   select public.kirim_pengingat();
-- Untuk mengulang demo pengingat:
--   delete from public.notifikasi where jenis in ('pengingat_h2', 'pengingat_h1');
-- =====================================================================