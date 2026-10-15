-- Run ONCE on a NEW empty Supabase project. Never use with an existing populated schema without review.
create extension if not exists pgcrypto;
create table public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text not null default '',role text not null default 'client' check(role in ('admin','engineer','technician','client')));
create table public.sites(id uuid primary key default gen_random_uuid(),name text not null unique);
create table public.plants(id uuid primary key default gen_random_uuid(),site_id uuid not null references public.sites(id),name text not null,dc_capacity_kw numeric(12,2) not null check(dc_capacity_kw>0),unique(site_id,name));
create table public.plant_assignments(user_id uuid not null references public.profiles(id) on delete cascade,plant_id uuid not null references public.plants(id) on delete cascade,primary key(user_id,plant_id));
create table public.daily_readings(id uuid primary key default gen_random_uuid(),plant_id uuid not null references public.plants(id),report_date date not null,inverter_kwh numeric(14,2) not null check(inverter_kwh>=0),export_kwh numeric(14,2) check(export_kwh>=0),import_kwh numeric(14,2) check(import_kwh>=0),weather text not null default 'Unknown',approved boolean not null default false,created_by uuid not null references auth.users(id),created_at timestamptz not null default now(),unique(plant_id,report_date));
create table public.fault_events(id uuid primary key default gen_random_uuid(),plant_id uuid not null references public.plants(id),description text not null,status text not null default 'open' check(status in ('open','closed')),created_by uuid not null references auth.users(id),created_at timestamptz not null default now());
create table public.maintenance_jobs(id uuid primary key default gen_random_uuid(),plant_id uuid not null references public.plants(id),activity text not null,description text not null,created_by uuid not null references auth.users(id),created_at timestamptz not null default now());
create index on public.daily_readings(plant_id,report_date desc);
create index on public.fault_events(plant_id,created_at desc);
create index on public.maintenance_jobs(plant_id,created_at desc);
-- Privileged role checks must not depend on caller-readable profile rows.
create function public.is_admin() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role='admin') $$;
create function public.my_role() returns text language sql stable security definer set search_path='' as $$ select role from public.profiles where id=(select auth.uid()) $$;
create function public.has_plant(p uuid) returns boolean language sql stable security definer set search_path='' as $$ select public.is_admin() or exists(select 1 from public.plant_assignments where user_id=(select auth.uid()) and plant_id=p) $$;
revoke all on function public.is_admin() from public;
revoke all on function public.my_role() from public;
revoke all on function public.has_plant(uuid) from public;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.my_role() to authenticated;
grant execute on function public.has_plant(uuid) to authenticated;
alter table public.profiles enable row level security;
alter table public.sites enable row level security;
alter table public.plants enable row level security;
alter table public.plant_assignments enable row level security;
alter table public.daily_readings enable row level security;
alter table public.fault_events enable row level security;
alter table public.maintenance_jobs enable row level security;
create policy profile_read on public.profiles for select to authenticated using(id=(select auth.uid()) or public.is_admin());
create policy profile_admin_write on public.profiles for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy site_read on public.sites for select to authenticated using(public.is_admin() or exists(select 1 from public.plants p where p.site_id=sites.id and public.has_plant(p.id)));
create policy site_admin_insert on public.sites for insert to authenticated with check(public.is_admin());
create policy site_admin_update on public.sites for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy plant_read on public.plants for select to authenticated using(public.has_plant(id));
create policy plant_admin_insert on public.plants for insert to authenticated with check(public.is_admin());
create policy plant_admin_update on public.plants for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy assignment_read on public.plant_assignments for select to authenticated using(user_id=(select auth.uid()) or public.is_admin());
create policy assignment_admin_write on public.plant_assignments for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy reading_read on public.daily_readings for select to authenticated using(public.has_plant(plant_id) and (public.my_role()<>'client' or approved));
create policy reading_write on public.daily_readings for insert to authenticated with check(public.has_plant(plant_id) and public.my_role() in ('admin','engineer') and created_by=(select auth.uid()) and approved=false);
-- Approval requires a separate admin-only UPDATE, not a client/engineer write.
create policy reading_admin_update on public.daily_readings for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy fault_read on public.fault_events for select to authenticated using(public.has_plant(plant_id));
create policy fault_insert on public.fault_events for insert to authenticated with check(public.has_plant(plant_id) and public.my_role() in ('admin','engineer','technician') and created_by=(select auth.uid()));
create policy fault_admin_update on public.fault_events for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy maintenance_read on public.maintenance_jobs for select to authenticated using(public.has_plant(plant_id));
create policy maintenance_insert on public.maintenance_jobs for insert to authenticated with check(public.has_plant(plant_id) and public.my_role() in ('admin','engineer','technician') and created_by=(select auth.uid()));
-- No public or anonymous table access. Never create permissive anonymous policies.
