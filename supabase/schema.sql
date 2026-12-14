create table if not exists public.tools (
  id text not null,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null,
  category text not null default 'Other',
  status text not null default 'active'
    check (status in ('active', 'service', 'missing')),
  serial text not null default '',
  location text not null default '',
  notes text not null default '',
  photo text not null default '',
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

alter table public.tools enable row level security;

revoke all on table public.tools from anon;
grant select, insert, update, delete on table public.tools to authenticated;

drop policy if exists "Users manage their own tools" on public.tools;
create policy "Users manage their own tools"
  on public.tools
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create index if not exists tools_user_updated_at_idx
  on public.tools (user_id, updated_at desc);
