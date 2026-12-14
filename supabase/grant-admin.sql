-- Replace ADMIN_EMAIL_HERE with the email used to create the account, then run in Supabase SQL Editor.
do $$
declare
  target_user_id uuid;
begin
  select id into target_user_id
  from auth.users
  where lower(email) = lower('ADMIN_EMAIL_HERE');

  if target_user_id is null then
    raise exception 'No Supabase user found for the supplied email. Create the account first.';
  end if;

  update auth.users
  set raw_app_meta_data =
    coalesce(raw_app_meta_data, '{}'::jsonb) || jsonb_build_object('role', 'admin')
  where id = target_user_id;
end;
$$;
