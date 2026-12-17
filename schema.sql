-- Supabase → SQL Editor 에 붙여 넣고 Run 하세요. (한 번만)

create table if not exists public.entries (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  type text not null check (type in ('out', 'in')),
  amt bigint not null check (amt > 0),
  cat text not null,
  memo text not null default '',
  date date not null,
  at bigint not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists entries_user_date on public.entries (user_id, date);

create table if not exists public.settings (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  budget bigint not null default 1000000,
  goal bigint not null default 0,
  trip date,
  start bigint not null default 0
);

-- 로그인한 사용자가 앱에서 이 표를 쓸 수 있게 (Data API 노출)
grant select, insert, update, delete on public.entries to authenticated;
grant select, insert, update, delete on public.settings to authenticated;

-- 본인 기록만 읽고 쓸 수 있게
alter table public.entries enable row level security;
alter table public.settings enable row level security;

drop policy if exists "own entries" on public.entries;
create policy "own entries" on public.entries
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own settings" on public.settings;
create policy "own settings" on public.settings
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
