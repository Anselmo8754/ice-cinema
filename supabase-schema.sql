-- ICE CINEMA — Supabase SQL
-- Execute tudo no SQL Editor do seu projeto Supabase.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and is_admin = true);
$$;

create table if not exists public.movies (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  genre text not null,
  description text,
  year text,
  duration_rating text,
  video_url text,
  poster_url text,
  published boolean not null default false,
  rights_confirmed boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.votes (
  user_id uuid primary key references auth.users(id) on delete cascade,
  genre text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.suggestions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  reason text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.movies enable row level security;
alter table public.votes enable row level security;
alter table public.suggestions enable row level security;
alter table public.site_settings enable row level security;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles for select
using (id = auth.uid() or public.is_admin());

drop policy if exists "public read published movies" on public.movies;
create policy "public read published movies" on public.movies for select
using (published = true or public.is_admin());

drop policy if exists "admins insert movies" on public.movies;
create policy "admins insert movies" on public.movies for insert
with check (public.is_admin() and rights_confirmed = true);

drop policy if exists "admins update movies" on public.movies;
create policy "admins update movies" on public.movies for update
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "admins delete movies" on public.movies;
create policy "admins delete movies" on public.movies for delete
using (public.is_admin());

drop policy if exists "users read own vote" on public.votes;
create policy "users read own vote" on public.votes for select
using (user_id = auth.uid() or public.is_admin());

drop policy if exists "users insert own vote" on public.votes;
create policy "users insert own vote" on public.votes for insert
with check (user_id = auth.uid());

drop policy if exists "users update own vote" on public.votes;
create policy "users update own vote" on public.votes for update
using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "users read own suggestions or admin" on public.suggestions;
create policy "users read own suggestions or admin" on public.suggestions for select
using (user_id = auth.uid() or public.is_admin());

drop policy if exists "users submit own suggestions" on public.suggestions;
create policy "users submit own suggestions" on public.suggestions for insert
with check (user_id = auth.uid());

drop policy if exists "admins update suggestions" on public.suggestions;
create policy "admins update suggestions" on public.suggestions for update
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "public read live setting" on public.site_settings;
create policy "public read live setting" on public.site_settings for select
using (key = 'live');

drop policy if exists "admins manage settings" on public.site_settings;
create policy "admins manage settings" on public.site_settings for all
using (public.is_admin()) with check (public.is_admin());

-- View para totalização dos votos por gênero.
create or replace view public.vote_totals as
select genre, count(*)::integer as votes
from public.votes
group by genre;

-- IMPORTANTE: depois de criar sua conta pelo site, promova seu usuário a admin:
-- 1) Supabase > Authentication > Users: copie o UUID da sua conta.
-- 2) Troque COLE-SEU-UUID e execute:
-- update public.profiles set is_admin = true where id = 'COLE-SEU-UUID';
