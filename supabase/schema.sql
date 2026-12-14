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
drop policy if exists "Users and admins manage tools" on public.tools;
create policy "Users and admins manage tools"
  on public.tools
  for all
  to authenticated
  using (
    (select auth.uid()) = user_id
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  )
  with check (
    (select auth.uid()) = user_id
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );

create index if not exists tools_user_updated_at_idx
  on public.tools (user_id, updated_at desc);

create table if not exists public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  email text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
revoke all on table public.profiles from anon;
revoke insert, update, delete on table public.profiles from authenticated;
grant select on table public.profiles to authenticated;

drop policy if exists "Users and admins read profiles" on public.profiles;
create policy "Users and admins read profiles"
  on public.profiles
  for select
  to authenticated
  using (
    user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );

create or replace function public.sync_auth_user_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id, email)
  values (new.id, new.email)
  on conflict (user_id)
  do update set email = excluded.email;
  return new;
end;
$$;

revoke all on function public.sync_auth_user_profile() from public, anon, authenticated;

drop trigger if exists sync_auth_user_profile on auth.users;
create trigger sync_auth_user_profile
  after insert or update of email on auth.users
  for each row execute function public.sync_auth_user_profile();

insert into public.profiles (user_id, email)
select id, email from auth.users
on conflict (user_id) do update set email = excluded.email;
