create table if not exists public.favorite_accounts (
  user_id uuid not null references public.profiles(id) on delete cascade,
  favorite_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, favorite_id),
  constraint favorite_accounts_no_self check (user_id <> favorite_id)
);

create index if not exists favorite_accounts_favorite_idx on public.favorite_accounts(favorite_id);
alter table public.favorite_accounts enable row level security;

drop policy if exists "Users can view own favorites" on public.favorite_accounts;
create policy "Users can view own favorites" on public.favorite_accounts
  for select using (auth.uid() = user_id);
drop policy if exists "Users can add own followed favorites" on public.favorite_accounts;
create policy "Users can add own followed favorites" on public.favorite_accounts
  for insert with check (
    auth.uid() = user_id and auth.uid() <> favorite_id
    and exists (
      select 1 from public.follows
      where follower_id = auth.uid() and following_id = favorite_id
    )
  );
drop policy if exists "Users can remove own favorites" on public.favorite_accounts;
create policy "Users can remove own favorites" on public.favorite_accounts
  for delete using (auth.uid() = user_id);
