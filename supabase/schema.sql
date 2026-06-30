-- ============================================================
--  Medical Registration Platform — Supabase schema
--  منصة التسجيل الطبي — قاعدة بيانات Supabase
-- ============================================================
--  Run this once in your Supabase project:
--    Dashboard → SQL Editor → New query → paste → Run
--
--  The web app (index.html) stores ALL of its data in a single
--  row of this table (id = 'main') as JSON, and syncs it through
--  the Supabase REST API using the public "anon" key.
-- ============================================================

-- 1) Table -----------------------------------------------------
create table if not exists public.platform_data (
  id          text        primary key,
  products    jsonb       not null default '[]'::jsonb,
  performance jsonb       not null default '[]'::jsonb,
  upload_log  jsonb       not null default '[]'::jsonb,
  settings    jsonb       not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);

-- 2) Seed the single row the app reads/writes (id = 'main') -----
--    The app uses PATCH (update); without this row, saves are
--    silently dropped. This insert is safe to run repeatedly.
insert into public.platform_data (id)
values ('main')
on conflict (id) do nothing;

-- 3) Row Level Security ---------------------------------------
alter table public.platform_data enable row level security;

-- The static site authenticates with the public "anon" key only,
-- so anon must be allowed to read and write this shared row.
--
-- ⚠️  SECURITY NOTE: anyone who can open the site (and therefore
--     has the anon key) can read and modify this data. This is a
--     shared, public dataset. Do NOT store secrets in it. App
--     login passwords live inside `settings` and are only a UI
--     gate — they are not real database security.
drop policy if exists "anon select platform_data" on public.platform_data;
drop policy if exists "anon insert platform_data" on public.platform_data;
drop policy if exists "anon update platform_data" on public.platform_data;

create policy "anon select platform_data"
  on public.platform_data
  for select
  to anon
  using (true);

create policy "anon insert platform_data"
  on public.platform_data
  for insert
  to anon
  with check (true);

create policy "anon update platform_data"
  on public.platform_data
  for update
  to anon
  using (true)
  with check (true);
