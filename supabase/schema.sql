begin;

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

alter table public.tools drop constraint if exists tools_status_check;
alter table public.tools add constraint tools_status_check
  check (status in ('active', 'service', 'missing', 'damaged', 'warehouse'));

alter table public.tools enable row level security;

revoke all on table public.tools from anon;
grant select, insert, update, delete on table public.tools to authenticated;

drop policy if exists "Users manage their own tools" on public.tools;
drop policy if exists "Users and admins manage tools" on public.tools;
drop policy if exists "Users and shared members manage tools" on public.tools;

create index if not exists tools_user_updated_at_idx
  on public.tools (user_id, updated_at desc);

create table if not exists public.shared_inventory_members (
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  member_user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  accepted_at timestamptz,
  primary key (owner_user_id, member_user_id),
  check (owner_user_id <> member_user_id)
);

alter table public.shared_inventory_members add column if not exists accepted_at timestamptz;
alter table public.shared_inventory_members drop constraint if exists shared_inventory_members_member_user_id_key;
create unique index if not exists shared_inventory_one_accepted_owner_idx
  on public.shared_inventory_members (member_user_id) where accepted_at is not null;

alter table public.shared_inventory_members enable row level security;
revoke all on table public.shared_inventory_members from anon, authenticated;
grant select on table public.shared_inventory_members to authenticated;

drop policy if exists "Users read their inventory memberships" on public.shared_inventory_members;
create policy "Users read their inventory memberships"
  on public.shared_inventory_members
  for select
  to authenticated
  using (
    owner_user_id = (select auth.uid())
    or member_user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );

create policy "Users and shared members manage tools"
  on public.tools
  for all
  to authenticated
  using (
    (select auth.uid()) = user_id
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
    or exists (
      select 1
      from public.shared_inventory_members m
      where m.owner_user_id = tools.user_id
        and m.member_user_id = (select auth.uid())
        and m.accepted_at is not null
    )
  )
  with check (
    (select auth.uid()) = user_id
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
    or exists (
      select 1
      from public.shared_inventory_members m
      where m.owner_user_id = tools.user_id
        and m.member_user_id = (select auth.uid())
        and m.accepted_at is not null
    )
  );

create table if not exists public.job_locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  address text not null default '',
  unique (user_id, name)
);

alter table public.job_locations add column if not exists address text not null default '';

create table if not exists public.job_location_photos (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null references public.job_locations (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  photo text not null,
  created_at timestamptz not null default now()
);

create index if not exists job_location_photos_location_created_at_idx
  on public.job_location_photos (location_id, created_at desc);

alter table public.job_locations enable row level security;
revoke all on table public.job_locations from anon;
grant select, insert, update, delete on table public.job_locations to authenticated;

alter table public.job_location_photos enable row level security;
revoke all on table public.job_location_photos from anon;
grant select, insert, update, delete on table public.job_location_photos to authenticated;

drop policy if exists "Users and shared members manage job locations" on public.job_locations;
create policy "Users and shared members manage job locations"
  on public.job_locations for all to authenticated
  using (
    user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
    or exists (
      select 1 from public.shared_inventory_members m
      where m.owner_user_id = job_locations.user_id
        and m.member_user_id = (select auth.uid())
        and m.accepted_at is not null
    )
  )
  with check (
    user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
    or exists (
      select 1 from public.shared_inventory_members m
      where m.owner_user_id = job_locations.user_id
        and m.member_user_id = (select auth.uid())
        and m.accepted_at is not null
    )
  );

drop policy if exists "Users and shared members manage job location photos" on public.job_location_photos;
create policy "Users and shared members manage job location photos"
  on public.job_location_photos for all to authenticated
  using (
    exists (
      select 1 from public.job_locations l
      where l.id = job_location_photos.location_id
        and l.user_id = job_location_photos.user_id
    )
    and (
      job_location_photos.user_id = (select auth.uid())
      or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
      or exists (
        select 1 from public.shared_inventory_members m
        where m.owner_user_id = job_location_photos.user_id
          and m.member_user_id = (select auth.uid())
          and m.accepted_at is not null
      )
    )
  )
  with check (
    exists (
      select 1 from public.job_locations l
      where l.id = job_location_photos.location_id
        and l.user_id = job_location_photos.user_id
    )
    and (
      job_location_photos.user_id = (select auth.uid())
      or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
      or exists (
        select 1 from public.shared_inventory_members m
        where m.owner_user_id = job_location_photos.user_id
          and m.member_user_id = (select auth.uid())
          and m.accepted_at is not null
      )
    )
  );

create or replace function public.prevent_inventory_owner_change()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if new.user_id is distinct from old.user_id
     and (select auth.jwt() -> 'app_metadata' ->> 'role') is distinct from 'admin' then
    raise exception 'Only an admin may change an inventory owner.';
  end if;
  return new;
end;
$$;

drop trigger if exists prevent_inventory_owner_change on public.tools;
create trigger prevent_inventory_owner_change before update of user_id on public.tools
  for each row execute function public.prevent_inventory_owner_change();
drop trigger if exists prevent_inventory_owner_change on public.job_locations;
create trigger prevent_inventory_owner_change before update of user_id on public.job_locations
  for each row execute function public.prevent_inventory_owner_change();
drop trigger if exists prevent_inventory_owner_change on public.job_location_photos;
create trigger prevent_inventory_owner_change before update of user_id on public.job_location_photos
  for each row execute function public.prevent_inventory_owner_change();

create or replace function public.share_inventory(member_email text)
returns void language plpgsql security definer set search_path = ''
as $$
declare
  owner_id uuid := auth.uid();
  member_id uuid;
begin
  if owner_id is null then raise exception 'Sign in to share your inventory.'; end if;
  select id into member_id from auth.users
    where lower(email) = lower(trim(member_email)) and email_confirmed_at is not null;
  if member_id is null then raise exception 'No confirmed account found. Ask them to sign up and confirm their email first.'; end if;
  if member_id = owner_id then raise exception 'You cannot share an inventory with yourself.'; end if;
  lock table public.shared_inventory_members in share row exclusive mode;
  if exists (select 1 from public.shared_inventory_members where member_user_id = owner_id and accepted_at is not null) then
    raise exception 'Shared members cannot share another inventory.';
  end if;
  if exists (select 1 from public.shared_inventory_members where owner_user_id = member_id and accepted_at is not null) then
    raise exception 'This account already owns a shared inventory.';
  end if;
  if exists (select 1 from public.shared_inventory_members where member_user_id = member_id and owner_user_id <> owner_id and accepted_at is not null) then
    raise exception 'This account already belongs to another shared inventory.';
  end if;
  insert into public.shared_inventory_members (owner_user_id, member_user_id)
    values (owner_id, member_id) on conflict (owner_user_id, member_user_id) do nothing;
end;
$$;

create or replace function public.respond_inventory_share(owner_id uuid, accept_share boolean)
returns void language plpgsql security definer set search_path = ''
as $$
declare
  member_id uuid := auth.uid();
begin
  if member_id is null then raise exception 'Sign in to manage sharing.'; end if;
  if accept_share is null then raise exception 'Choose whether to accept the invitation.'; end if;
  lock table public.shared_inventory_members in share row exclusive mode;
  if accept_share then
    if exists (select 1 from public.shared_inventory_members
               where member_user_id = member_id and accepted_at is not null) then
      raise exception 'Your account already belongs to a shared inventory.';
    end if;
    if exists (select 1 from public.shared_inventory_members
               where owner_user_id = member_id and accepted_at is not null) then
      raise exception 'Remove access to your shared inventory before accepting another.';
    end if;
    if exists (select 1 from public.shared_inventory_members
               where member_user_id = owner_id and accepted_at is not null) then
      raise exception 'This inventory is no longer available for sharing.';
    end if;
    update public.shared_inventory_members set accepted_at = now()
      where owner_user_id = owner_id and member_user_id = member_id and accepted_at is null;
    if not found then raise exception 'Pending invitation not found.'; end if;
    delete from public.shared_inventory_members
      where (member_user_id = member_id and owner_user_id <> owner_id and accepted_at is null)
         or (owner_user_id = member_id and accepted_at is null);
  else
    delete from public.shared_inventory_members
      where owner_user_id = owner_id and member_user_id = member_id and accepted_at is null;
    if not found then raise exception 'Pending invitation not found.'; end if;
  end if;
end;
$$;

create or replace function public.revoke_inventory_share(member_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if auth.uid() is null then raise exception 'Sign in to manage sharing.'; end if;
  delete from public.shared_inventory_members
    where owner_user_id = auth.uid() and member_user_id = member_id;
  if not found then raise exception 'Shared access not found.'; end if;
end;
$$;

revoke all on function public.share_inventory(text) from public, anon;
revoke all on function public.revoke_inventory_share(uuid) from public, anon;
revoke all on function public.respond_inventory_share(uuid, boolean) from public, anon;
grant execute on function public.share_inventory(text) to authenticated;
grant execute on function public.revoke_inventory_share(uuid) to authenticated;
grant execute on function public.respond_inventory_share(uuid, boolean) to authenticated;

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
drop policy if exists "Users read shared inventory profiles" on public.profiles;
create policy "Users read shared inventory profiles"
  on public.profiles
  for select
  to authenticated
  using (
    user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
    or exists (
      select 1
      from public.shared_inventory_members m
      where (m.owner_user_id = (select auth.uid()) and m.member_user_id = profiles.user_id)
        or (m.member_user_id = (select auth.uid()) and m.owner_user_id = profiles.user_id)
    )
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

commit;
