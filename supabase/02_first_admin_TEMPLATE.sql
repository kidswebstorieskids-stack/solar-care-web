-- First create your admin user in Supabase > Authentication > Users.
-- Replace ONLY the UUID below. Run in SQL Editor as project owner, not from the app.
insert into public.profiles(id,full_name,role)
values ('REPLACE_WITH_REAL_AUTH_USER_UUID'::uuid,'SolarOps Admin','admin')
on conflict(id) do update set full_name=excluded.full_name,role='admin';
