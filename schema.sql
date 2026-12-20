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

-- ===== 업데이트 2 =====
-- 업데이트 2: 고정지출, 이월, 저축(여행 통장). Supabase → SQL Editor 에 붙여 넣고 Run (한 번만)

-- 기록 종류에 '저축' 추가
alter table public.entries drop constraint if exists entries_type_check;
alter table public.entries add constraint entries_type_check check (type in ('out', 'in', 'save'));

-- 고정지출 목록 (매달 정해진 날에 자동으로 지출 기록)
create table if not exists public.fixed (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  amt bigint not null check (amt > 0),
  cat text not null,
  day int not null check (day between 1 and 31),
  active boolean not null default true,
  last text not null default '',
  created_at timestamptz not null default now()
);

-- 달마다 이월 결정 (이월함 / 안 함)
create table if not exists public.carry (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  month text not null,
  amount bigint not null default 0,
  ok boolean not null,
  primary key (user_id, month)
);

grant select, insert, update, delete on public.fixed to authenticated;
grant select, insert, update, delete on public.carry to authenticated;
alter table public.fixed enable row level security;
alter table public.carry enable row level security;

drop policy if exists "own fixed" on public.fixed;
create policy "own fixed" on public.fixed for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own carry" on public.carry;
create policy "own carry" on public.carry for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ===== 업데이트 3 =====

-- 저축 기록이 어느 통장에 들어갔는지
alter table public.entries add column if not exists jar text not null default '';

-- 저축 통장
create table if not exists public.jars (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  kind text not null check (kind in ('trip', '적금', '예금', '기타')),
  goal bigint not null default 0,
  due text not null default '',
  start bigint not null default 0,
  color text not null default '',
  done boolean not null default false,
  created_at timestamptz not null default now()
);

grant select, insert, update, delete on public.jars to authenticated;
alter table public.jars enable row level security;
drop policy if exists "own jars" on public.jars;
create policy "own jars" on public.jars for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ===== 업데이트 4 =====
alter table public.entries drop constraint if exists entries_type_check;
alter table public.entries add constraint entries_type_check check (type in ('out', 'in', 'save', 'take'));
