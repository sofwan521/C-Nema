-- Prompt 5: review this migration before applying in Supabase SQL Editor.
-- No database credentials are needed in this file. Apply once to a new schema.
begin;

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  movie_id bigint not null check (movie_id > 0),
  title text not null check (char_length(btrim(title)) > 0),
  poster_path text,
  genres jsonb not null default '[]'::jsonb check (jsonb_typeof(genres) = 'array'),
  release_year integer check (release_year between 1 and 9999),
  rating smallint not null check (rating between 1 and 5),
  review_text text not null default '' check (char_length(review_text) <= 500),
  watched_date date not null,
  created_at timestamptz not null default now(),
  constraint reviews_user_movie_unique unique (user_id, movie_id),
  constraint reviews_watched_not_future check (
    watched_date <= (now() at time zone 'Asia/Jakarta')::date
  )
);

create table public.watchlist (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  movie_id bigint not null check (movie_id > 0),
  title text not null check (char_length(btrim(title)) > 0),
  poster_path text,
  genres jsonb not null default '[]'::jsonb check (jsonb_typeof(genres) = 'array'),
  release_year integer check (release_year between 1 and 9999),
  created_at timestamptz not null default now(),
  constraint watchlist_user_movie_unique unique (user_id, movie_id)
);

create index reviews_user_watched_idx on public.reviews (user_id, watched_date desc, created_at desc);
create index watchlist_user_created_idx on public.watchlist (user_id, created_at desc);

alter table public.reviews enable row level security;
alter table public.reviews force row level security;
alter table public.watchlist enable row level security;
alter table public.watchlist force row level security;

revoke all on public.reviews, public.watchlist from public, anon, authenticated;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.reviews, public.watchlist to authenticated;

create policy reviews_select_own on public.reviews for select to authenticated
  using ((select auth.uid()) = user_id);
create policy reviews_insert_own on public.reviews for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy reviews_update_own on public.reviews for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy reviews_delete_own on public.reviews for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy watchlist_select_own on public.watchlist for select to authenticated
  using ((select auth.uid()) = user_id);
create policy watchlist_insert_own on public.watchlist for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy watchlist_update_own on public.watchlist for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy watchlist_delete_own on public.watchlist for delete to authenticated
  using ((select auth.uid()) = user_id);

create function public.c_nema_remove_reviewed_watchlist()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  delete from public.watchlist
    where user_id = new.user_id and movie_id = new.movie_id;
  return new;
end;
$$;

-- Trigger execution uses the caller's RLS identity. Review and removal share
-- the same transaction: a failed review cannot remove a watchlist item.
create trigger reviews_remove_watchlist
  after insert or update on public.reviews
  for each row execute function public.c_nema_remove_reviewed_watchlist();
revoke all on function public.c_nema_remove_reviewed_watchlist() from public, anon, authenticated;

commit;
