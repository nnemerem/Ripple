-- Private-account follow requests and safe removal of a follower.
create table if not exists public.follow_requests (
  requester_id uuid not null references public.profiles(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (requester_id, target_id),
  constraint follow_requests_no_self check (requester_id <> target_id)
);

create index if not exists follow_requests_target_created_idx
  on public.follow_requests(target_id, created_at desc);

alter table public.follow_requests enable row level security;

drop policy if exists "follow requests visible to participants" on public.follow_requests;
create policy "follow requests visible to participants"
  on public.follow_requests for select
  using (auth.uid() = requester_id or auth.uid() = target_id);

drop policy if exists "requester can create follow request" on public.follow_requests;
create policy "requester can create follow request"
  on public.follow_requests for insert
  with check (
    auth.uid() = requester_id
    and exists (
      select 1 from public.profiles
      where id = target_id and is_private = true
    )
  );

drop policy if exists "participants can cancel or reject request" on public.follow_requests;
create policy "participants can cancel or reject request"
  on public.follow_requests for delete
  using (auth.uid() = requester_id or auth.uid() = target_id);

-- Acceptance must create a follow edge owned by the requester while the
-- private account owner is signed in; use a narrowly-scoped security-definer RPC.
create or replace function public.accept_follow_request(p_requester_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_target_id uuid := auth.uid();
begin
  if v_target_id is null then
    raise exception 'Authentication required';
  end if;
  if not exists (
    select 1 from public.follow_requests
    where requester_id = p_requester_id and target_id = v_target_id
  ) then
    raise exception 'Follow request not found';
  end if;

  insert into public.follows (follower_id, following_id, created_at)
  values (p_requester_id, v_target_id, now())
  on conflict (follower_id, following_id) do nothing;

  delete from public.follow_requests
  where requester_id = p_requester_id and target_id = v_target_id;
end;
$$;

revoke all on function public.accept_follow_request(uuid) from public;
grant execute on function public.accept_follow_request(uuid) to authenticated;

-- A private account owner may remove a follower; the original policy only
-- allowed a user to remove their own outgoing follow.
drop policy if exists "Users can remove own followers" on public.follows;
create policy "Users can remove own followers" on public.follows
  for delete using (auth.uid() = following_id);
