-- THE VOID ROOM: community posts and private secrets
-- Public posts are anonymous: the table intentionally stores no user_id.
create table if not exists public.public_posts (
  id uuid primary key default gen_random_uuid(),
  title text not null default 'Anonymous thought' check (char_length(title) between 3 and 120),
  content text not null check (char_length(content) between 1 and 500),
  created_at timestamptz not null default now()
);

-- Keep existing installations compatible with the required title column.
alter table public.public_posts
  add column if not exists title text not null default 'Anonymous thought';

alter table public.public_posts
  drop constraint if exists public_posts_title_check;
alter table public.public_posts
  add constraint public_posts_title_check check (char_length(title) between 3 and 120);
alter table public.public_posts
  drop constraint if exists public_posts_content_check;
alter table public.public_posts
  add constraint public_posts_content_check check (char_length(content) between 1 and 500);

alter table public.public_posts enable row level security;
drop policy if exists "Anyone can read public posts" on public.public_posts;
drop policy if exists "Public can read posts" on public.public_posts;
drop policy if exists "Anyone can add public posts" on public.public_posts;
drop policy if exists "Public can submit posts" on public.public_posts;
drop policy if exists "Public can submit anonymous posts" on public.public_posts;

create policy "Public can read posts"
  on public.public_posts for select
  to anon, authenticated
  using (true);

create policy "Public can submit anonymous posts"
  on public.public_posts for insert
  to anon, authenticated
  with check (
    char_length(title) between 3 and 120
    and char_length(content) between 1 and 500
  );

grant select, insert on public.public_posts to anon, authenticated;

create table if not exists public.private_secrets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  content text not null check (char_length(content) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.private_secrets enable row level security;
drop policy if exists "Users can read their own secrets" on public.private_secrets;
create policy "Users can read their own secrets" on public.private_secrets for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can add their own secrets" on public.private_secrets;
create policy "Users can add their own secrets" on public.private_secrets for insert to authenticated with check (auth.uid() = user_id);
grant select, insert on public.private_secrets to authenticated;
