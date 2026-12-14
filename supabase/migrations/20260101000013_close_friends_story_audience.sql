create table if not exists public.close_friends (
  user_id uuid not null references public.profiles(id) on delete cascade,
  friend_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  constraint close_friends_no_self check (user_id <> friend_id)
);

create index if not exists close_friends_friend_idx on public.close_friends(friend_id);
alter table public.close_friends enable row level security;

drop policy if exists "Users can view own close friends" on public.close_friends;
create policy "Users can view own close friends" on public.close_friends
  for select using (auth.uid() = user_id);
drop policy if exists "Users can add own close friends" on public.close_friends;
create policy "Users can add own close friends" on public.close_friends
  for insert with check (
    auth.uid() = user_id and auth.uid() <> friend_id
    and exists (select 1 from public.follows where follower_id = auth.uid() and following_id = friend_id)
  );
drop policy if exists "Users can remove own close friends" on public.close_friends;
create policy "Users can remove own close friends" on public.close_friends
  for delete using (auth.uid() = user_id);

create or replace function public.is_close_friend(p_owner_id uuid, p_viewer_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.close_friends
    where user_id = p_owner_id and friend_id = p_viewer_id
  );
$$;
revoke all on function public.is_close_friend(uuid, uuid) from public;
grant execute on function public.is_close_friend(uuid, uuid) to authenticated;

alter table public.stories
  add column if not exists audience text not null default 'everyone'
  check (audience in ('everyone', 'close_friends'));

drop policy if exists "Stories are viewable by everyone" on public.stories;
create policy "Stories are viewable by audience" on public.stories
  for select using (
    expires_at > now()
    and (
      audience = 'everyone'
      or auth.uid() = user_id
      or public.is_close_friend(stories.user_id, auth.uid())
    )
  );
