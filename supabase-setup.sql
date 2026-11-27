-- Протетика: налаштування бази Supabase.
-- Вставте весь цей текст у Supabase → SQL Editor → New query і натисніть Run.

create table if not exists public.orders (
  id         text primary key,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- Доступ лише для тих, хто увійшов під акаунтом лабораторії.
alter table public.orders enable row level security;

drop policy if exists "lab users full access" on public.orders;
create policy "lab users full access" on public.orders
  for all to authenticated using (true) with check (true);

-- Дозвіл на роботу з таблицею через API — лише для тих, хто увійшов.
grant select, insert, update, delete on public.orders to authenticated;

-- Миттєве оновлення на другому комп'ютері.
do $$
begin
  alter publication supabase_realtime add table public.orders;
exception when duplicate_object then null;
end $$;
