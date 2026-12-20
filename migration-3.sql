-- 업데이트 3: 저축 통장(여행별·적금·예금). Supabase → SQL Editor 에 붙여 넣고 Run (한 번만)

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
