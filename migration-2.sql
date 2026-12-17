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
