-- NewbornCare: data bayi, hasil bilirubin, jadwal kontrol, pengaturan.
-- Hanya menambah. Tabel lama tidak dihapus atau diganti.

-- 1. Data bayi: kolom tambahan di tabel yang sudah ada.
alter table public.children
  add column birth_at timestamptz,  -- tanggal DAN jam lahir (umur dihitung per jam)
  add column gestation_weeks smallint check (gestation_weeks between 20 and 45),
  add column birth_weight_gram integer check (birth_weight_gram between 200 and 8000),
  add column watch_bilirubin boolean not null default false,
  add column watch_cleft boolean not null default false,
  add column cleft_operated boolean not null default false;

-- 2. Hasil bilirubin. Foto tidak disimpan, hanya angkanya.
create table public.bilirubin_exams (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children (id) on delete cascade,
  type text not null check (type in ('tcb', 'tsb', 'camera')),
  taken_at timestamptz not null,
  mg_dl numeric(5, 2) not null check (mg_dl >= 0 and mg_dl <= 100),
  note text not null default '' check (char_length(note) <= 2000),
  created_at timestamptz not null default now()
);
create index bilirubin_exams_child_idx on public.bilirubin_exams (child_id, taken_at);

-- 3. Jadwal kontrol.
create table public.visits (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 500),
  place text not null default '' check (char_length(place) <= 500),
  visit_date date not null,
  created_at timestamptz not null default now()
);
create index visits_child_idx on public.visits (child_id, visit_date);

-- 4. Catatan untuk dokter dan pengaturan aplikasi, satu baris per ibu.
create table public.care_settings (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  doctor_note text not null default '' check (char_length(doctor_note) <= 5000),
  saved_articles text[] not null default '{}',
  text_scale smallint not null default 0 check (text_scale in (0, 2, 4)),
  updated_at timestamptz not null default now()
);
create trigger care_settings_updated_at before update on public.care_settings
  for each row execute function public.set_updated_at();

-- 5. Keamanan: tiap ibu hanya bisa membuka datanya sendiri.
alter table public.bilirubin_exams enable row level security;
alter table public.visits enable row level security;
alter table public.care_settings enable row level security;

create policy "bilirubin_exams: hanya pemilik anak" on public.bilirubin_exams
  for all to authenticated
  using (public.owns_child(child_id)) with check (public.owns_child(child_id));
create policy "visits: hanya pemilik anak" on public.visits
  for all to authenticated
  using (public.owns_child(child_id)) with check (public.owns_child(child_id));
create policy "care_settings: hanya pemilik" on public.care_settings
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Tanpa login: tidak ada akses sama sekali.
revoke all on public.bilirubin_exams, public.visits, public.care_settings
  from anon, authenticated;
grant select, insert, update, delete
  on public.bilirubin_exams, public.visits, public.care_settings
  to authenticated;
