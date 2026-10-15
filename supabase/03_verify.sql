select tablename,rowsecurity from pg_tables where schemaname='public' order by tablename;
select tablename,policyname,cmd from pg_policies where schemaname='public' order by tablename,policyname;
select id,role from public.profiles where role='admin';
