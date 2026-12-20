-- 업데이트 4: 통장에서 꺼내기. Supabase → SQL Editor 에 붙여 넣고 Run (한 번만)
alter table public.entries drop constraint if exists entries_type_check;
alter table public.entries add constraint entries_type_check check (type in ('out', 'in', 'save', 'take'));
