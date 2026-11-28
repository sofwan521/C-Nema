-- Read-only verification after manually applying the migration.
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public' and table_name in ('reviews', 'watchlist')
order by table_name, ordinal_position;

select relname, relrowsecurity, relforcerowsecurity
from pg_class where oid in ('public.reviews'::regclass, 'public.watchlist'::regclass);

select tablename, policyname, roles, cmd, qual, with_check
from pg_policies where schemaname = 'public' and tablename in ('reviews', 'watchlist');

select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public' and table_name in ('reviews', 'watchlist')
order by table_name, grantee, privilege_type;

select c.relname, con.conname, pg_get_constraintdef(con.oid)
from pg_constraint con join pg_class c on c.oid = con.conrelid
where con.conrelid in ('public.reviews'::regclass, 'public.watchlist'::regclass);

select indexname, indexdef from pg_indexes
where schemaname = 'public' and tablename in ('reviews', 'watchlist');

select tgname, pg_get_triggerdef(oid) from pg_trigger
where tgrelid = 'public.reviews'::regclass and not tgisinternal;
