-- =====================================================================
-- PEDULI LINGKUNGAN - BAGIAN 2: FUNGSI
-- Jalankan SETELAH bagian 1.
-- =====================================================================

-- Mengambil peran pengguna yang sedang login (dipakai aturan akses)
create function public.my_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select role from public.profiles where id = auth.uid();
$$;

create function public.is_pengurus()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select role = 'pengurus' from public.profiles where id = auth.uid()), false);
$$;

-- Pengecekan kode pengurus dari aplikasi SEBELUM mendaftar (untuk menampilkan pesan error)
create function public.cek_kode_pengurus(p_kode text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.kode_pengurus
    where kode = trim(p_kode)
      and (sekali_pakai = false or status = 'belum_dipakai')
  );
$$;

-- Membuat profil otomatis saat ada akun baru. Peran ditentukan DI SINI (server),
-- bukan oleh aplikasi: kode benar -> pengurus, selain itu -> anggota.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_nama    text := coalesce(nullif(trim(new.raw_user_meta_data ->> 'nama_lengkap'), ''), 'Pengguna');
  v_kode    text := nullif(trim(new.raw_user_meta_data ->> 'kode_pengurus'), '');
  v_role    text := 'anggota';
  v_kode_id uuid;
  v_sekali  boolean;
begin
  if v_kode is not null then
    select id, sekali_pakai into v_kode_id, v_sekali
    from public.kode_pengurus
    where kode = v_kode
      and (sekali_pakai = false or status = 'belum_dipakai')
    limit 1
    for update;

    if v_kode_id is not null then
      v_role := 'pengurus';
    end if;
  end if;

  insert into public.profiles (id, nama_lengkap, role)
  values (new.id, v_nama, v_role);

  if v_role = 'pengurus' and v_sekali then
    update public.kode_pengurus
    set status = 'sudah_dipakai', dipakai_oleh = new.id, dipakai_pada = now()
    where id = v_kode_id;
  end if;

  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Menolak usulan: ubah status, simpan alasan, buat notifikasi (satu kesatuan)
create function public.tolak_usulan(p_usulan_id uuid, p_alasan text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_usulan public.usulan_event;
begin
  if not public.is_pengurus() then
    raise exception 'Hanya Pengurus yang boleh menolak usulan';
  end if;
  if length(trim(coalesce(p_alasan, ''))) = 0 then
    raise exception 'Alasan penolakan wajib diisi';
  end if;

  select * into v_usulan from public.usulan_event where id = p_usulan_id for update;
  if not found then
    raise exception 'Usulan tidak ditemukan';
  end if;
  if v_usulan.status <> 'menunggu' then
    raise exception 'Usulan ini sudah diputuskan';
  end if;

  update public.usulan_event
  set status = 'ditolak',
      alasan_penolakan = trim(p_alasan),
      ditinjau_oleh = auth.uid(),
      ditinjau_pada = now()
  where id = p_usulan_id;

  insert into public.notifikasi (user_id, jenis, judul, isi, usulan_id)
  values (v_usulan.pengaju_id, 'usulan_ditolak', 'Usulanmu ditolak',
          'Alasan: ' || trim(p_alasan), p_usulan_id);
end;
$$;

-- Menyetujui usulan lewat Formulir Persetujuan: ubah status, buat event, buat notifikasi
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
  p_catatan          text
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

  insert into public.notifikasi (user_id, jenis, judul, isi, usulan_id, event_id)
  values (v_usulan.pengaju_id, 'usulan_disetujui', 'Usulanmu disetujui',
          case when v_catatan is null then 'Event sudah terbit.' else 'Catatan: ' || v_catatan end,
          p_usulan_id, v_event_id);

  return v_event_id;
end;
$$;

-- Hak menjalankan fungsi: hanya pengguna yang sudah login (kecuali pengecekan kode)
revoke execute on function public.tolak_usulan(uuid, text) from public, anon;
revoke execute on function public.setujui_usulan(uuid, date, time, time, integer, text, integer, integer, integer, text, text) from public, anon;
grant execute on function public.tolak_usulan(uuid, text) to authenticated;
grant execute on function public.setujui_usulan(uuid, date, time, time, integer, text, integer, integer, integer, text, text) to authenticated;
grant execute on function public.cek_kode_pengurus(text) to anon, authenticated;
