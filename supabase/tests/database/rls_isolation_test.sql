-- Run after the migration, as the SQL Editor postgres role, on a test project.
-- Requires pgTAP (Database > Extensions). Every fixture is rolled back.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

select has_table('public', 'reviews', 'reviews table exists');
select has_table('public', 'watchlist', 'watchlist table exists');
select col_type_is('public', 'reviews', 'id', 'uuid', 'Review IDs are UUIDs');
select col_type_is('public', 'watchlist', 'user_id', 'uuid', 'Watchlist owner is a UUID');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.reviews'::regclass), 'Review RLS enabled and forced');
select ok((select relrowsecurity and relforcerowsecurity from pg_class where oid = 'public.watchlist'::regclass), 'Watchlist RLS enabled and forced');
select ok(not has_table_privilege('anon', 'public.reviews', 'select,insert,update,delete'), 'Anonymous review grants revoked');
select ok(not has_table_privilege('anon', 'public.watchlist', 'select,insert,update,delete'), 'Anonymous watchlist grants revoked');

insert into auth.users (id, email) values
  ('c0000000-0000-4000-8000-000000000001', 'cnema-a@example.invalid'),
  ('c0000000-0000-4000-8000-000000000002', 'cnema-b@example.invalid');
insert into public.reviews(user_id, movie_id, title, rating, watched_date) values
  ('c0000000-0000-4000-8000-000000000001', 910001, 'A review', 5, (now() at time zone 'Asia/Jakarta')::date),
  ('c0000000-0000-4000-8000-000000000002', 910002, 'B review', 4, (now() at time zone 'Asia/Jakarta')::date);
insert into public.watchlist(user_id, movie_id, title) values
  ('c0000000-0000-4000-8000-000000000001', 920001, 'A watchlist'),
  ('c0000000-0000-4000-8000-000000000002', 920002, 'B watchlist');

set local role authenticated;
select set_config('request.jwt.claim.sub', 'c0000000-0000-4000-8000-000000000001', true);
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
select is((select count(*) from public.reviews where movie_id = 910001), 1::bigint, 'A can select own review');
select is((select count(*) from public.watchlist where movie_id = 920001), 1::bigint, 'A can select own watchlist');
select is((select count(*) from public.reviews where movie_id = 910002), 0::bigint, 'A cannot select B review');
select is((select count(*) from public.watchlist where movie_id = 920002), 0::bigint, 'A cannot select B watchlist');
select is_empty($$update public.reviews set title = 'blocked' where movie_id = 910002 returning id$$, 'A cannot update B review');
select is_empty($$delete from public.reviews where movie_id = 910002 returning id$$, 'A cannot delete B review');
select is_empty($$update public.watchlist set title = 'blocked' where movie_id = 920002 returning id$$, 'A cannot update B watchlist');
select is_empty($$delete from public.watchlist where movie_id = 920002 returning id$$, 'A cannot delete B watchlist');
select throws_ok($$insert into public.reviews(user_id,movie_id,title,rating,watched_date) values ('c0000000-0000-4000-8000-000000000002',930001,'blocked',4,current_date)$$, '42501', null, 'A cannot insert a review for B');
select throws_ok($$insert into public.watchlist(user_id,movie_id,title) values ('c0000000-0000-4000-8000-000000000002',930001,'blocked')$$, '42501', null, 'A cannot insert watchlist for B');
select throws_ok($$update public.reviews set user_id='c0000000-0000-4000-8000-000000000002' where movie_id=910001$$, '42501', null, 'A cannot transfer own review to B');
select throws_ok($$update public.watchlist set user_id='c0000000-0000-4000-8000-000000000002' where movie_id=920001$$, '42501', null, 'A cannot transfer own watchlist to B');
select results_eq($$update public.reviews set review_text='Own update' where movie_id=910001 returning movie_id$$, array[910001::bigint], 'A can update own review');
select results_eq($$update public.watchlist set title='Own update' where movie_id=920001 returning movie_id$$, array[920001::bigint], 'A can update own watchlist');

select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (910001,'duplicate',4,current_date)$$, '23505', null, 'Duplicate review per user/movie denied');
select throws_ok($$insert into public.watchlist(movie_id,title) values (920001,'duplicate')$$, '23505', null, 'Duplicate watchlist per user/movie denied');
select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (940001,'bad rating',0,current_date)$$, '23514', null, 'Rating below one rejected');
select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (940001,'bad rating',6,current_date)$$, '23514', null, 'Rating above five rejected');
select throws_ok($$insert into public.reviews(movie_id,title,rating,review_text,watched_date) values (940001,'long',4,repeat('x',501),current_date)$$, '23514', null, 'Review over 500 characters rejected');
select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (940001,'future',4,(now() at time zone 'Asia/Jakarta')::date+1)$$, '23514', null, 'Future watched date rejected by database');
select throws_ok($$update public.reviews set watched_date=(now() at time zone 'Asia/Jakarta')::date+1 where movie_id=910001$$, '23514', null, 'Future watched date update rejected by database');

-- Same movie for both owners: the trigger must delete only the caller's row.
insert into public.watchlist(movie_id,title) values (950001,'Atomic target');
reset role;
insert into public.watchlist(user_id,movie_id,title) values ('c0000000-0000-4000-8000-000000000002',950001,'B atomic target');
set local role authenticated;
select results_eq($$insert into public.reviews(movie_id,title,rating,watched_date) values (950001,'Atomic review',5,current_date) returning movie_id$$, array[950001::bigint], 'A can insert own review');
select is((select count(*) from public.watchlist where movie_id=950001), 0::bigint, 'Successful review removes matching A watchlist');
insert into public.watchlist(movie_id,title) values (950002,'Must survive failure');
select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (950002,'Invalid review',0,current_date)$$, '23514', null, 'Failed review rejected before trigger');
select is((select count(*) from public.watchlist where movie_id=950002), 1::bigint, 'Failed review leaves A watchlist intact');
insert into public.watchlist(movie_id,title) values (950001,'Remove on edit');
update public.reviews set rating=4 where movie_id=950001;
select is((select count(*) from public.watchlist where movie_id=950001), 0::bigint, 'Editing review also removes matching watchlist');

select set_config('request.jwt.claim.sub', 'c0000000-0000-4000-8000-000000000002', true);
select set_config('request.jwt.claims', '{"sub":"c0000000-0000-4000-8000-000000000002","role":"authenticated"}', true);
select is((select count(*) from public.reviews where movie_id=910001), 0::bigint, 'B cannot select A review');
select is((select count(*) from public.watchlist where movie_id=920001), 0::bigint, 'B cannot select A watchlist');
select is_empty($$update public.reviews set title='blocked' where movie_id=910001 returning id$$, 'B cannot update A review');
select is_empty($$delete from public.reviews where movie_id=910001 returning id$$, 'B cannot delete A review');
select is_empty($$update public.watchlist set title='blocked' where movie_id=920001 returning id$$, 'B cannot update A watchlist');
select is_empty($$delete from public.watchlist where movie_id=920001 returning id$$, 'B cannot delete A watchlist');
select is((select count(*) from public.watchlist where movie_id=950001), 1::bigint, 'A trigger never deletes B watchlist for same film');
select results_eq($$delete from public.reviews where movie_id=910002 returning movie_id$$, array[910002::bigint], 'B can delete own review');
select results_eq($$delete from public.watchlist where movie_id=920002 returning movie_id$$, array[920002::bigint], 'B can delete own watchlist');

set local role anon;
select set_config('request.jwt.claim.sub', '', true);
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select throws_ok($$select * from public.reviews$$, '42501', null, 'Anonymous cannot read reviews');
select throws_ok($$insert into public.reviews(movie_id,title,rating,watched_date) values (990001,'Anon',4,current_date)$$, '42501', null, 'Anonymous cannot insert reviews');
select throws_ok($$update public.reviews set title='Anon'$$, '42501', null, 'Anonymous cannot update reviews');
select throws_ok($$delete from public.reviews$$, '42501', null, 'Anonymous cannot delete reviews');
select throws_ok($$select * from public.watchlist$$, '42501', null, 'Anonymous cannot read watchlist');
select throws_ok($$insert into public.watchlist(movie_id,title) values (990001,'Anon')$$, '42501', null, 'Anonymous cannot insert watchlist');
select throws_ok($$update public.watchlist set title='Anon'$$, '42501', null, 'Anonymous cannot update watchlist');
select throws_ok($$delete from public.watchlist$$, '42501', null, 'Anonymous cannot delete watchlist');
reset role;
select * from finish();
rollback;
