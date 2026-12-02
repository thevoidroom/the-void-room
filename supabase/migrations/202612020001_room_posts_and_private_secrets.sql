-- THE VOID ROOM: community posts and private secrets
create table if not exists public.public_posts (
  id uuid primary key default gen_random_uuid(),
  content text not null check (char_length(content) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.public_posts enable row level security;
drop policy if exists "Anyone can read public posts" on public.public_posts;
create policy "Anyone can read public posts" on public.public_posts for select to anon, authenticated using (true);
drop policy if exists "Anyone can add public posts" on public.public_posts;
create policy "Anyone can add public posts" on public.public_posts for insert to anon, authenticated with check (true);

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
