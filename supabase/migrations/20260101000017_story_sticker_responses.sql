create table if not exists public.story_poll_votes (
  story_id uuid not null references public.stories(id) on delete cascade,
  element_index integer not null check (element_index >= 0),
  user_id uuid not null references public.profiles(id) on delete cascade,
  option_index integer not null check (option_index >= 0),
  created_at timestamptz not null default now(),
  primary key (story_id, element_index, user_id)
);

create table if not exists public.story_question_responses (
  id uuid primary key default gen_random_uuid(),
  story_id uuid not null references public.stories(id) on delete cascade,
  element_index integer not null check (element_index >= 0),
  user_id uuid not null references public.profiles(id) on delete cascade,
  response text not null check (char_length(response) between 1 and 500),
  created_at timestamptz not null default now()
);

create index if not exists story_poll_votes_story_element_idx
  on public.story_poll_votes(story_id, element_index);
create index if not exists story_question_responses_story_created_idx
  on public.story_question_responses(story_id, created_at desc);

create or replace function public.validate_story_sticker_response()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  v_option_count integer;
  v_has_question boolean;
begin
  if not exists (
    select 1 from public.stories s
    where s.id = new.story_id
      and s.expires_at > now()
      and (s.user_id = auth.uid() or s.audience = 'everyone'
        or public.is_close_friend(s.user_id))
  ) then
    raise exception 'Story is not visible';
  end if;

  if tg_table_name = 'story_poll_votes' then
    select jsonb_array_length(element.value->'poll'->'options')
      into v_option_count
      from public.stories s,
           jsonb_array_elements(s.elements) with ordinality as element(value, position)
      where s.id = new.story_id
        and element.position = new.element_index + 1
        and element.value ? 'poll';
    if v_option_count is null or new.option_index >= v_option_count then
      raise exception 'Invalid story poll option';
    end if;
  else
    select exists (
      select 1
      from public.stories s,
           jsonb_array_elements(s.elements) with ordinality as element(value, position)
      where s.id = new.story_id
        and element.position = new.element_index + 1
        and element.value ? 'question'
    ) into v_has_question;
    if not v_has_question then
      raise exception 'Story question not found';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists validate_story_poll_vote on public.story_poll_votes;
create trigger validate_story_poll_vote
  before insert or update on public.story_poll_votes
  for each row execute function public.validate_story_sticker_response();
drop trigger if exists validate_story_question_response on public.story_question_responses;
create trigger validate_story_question_response
  before insert on public.story_question_responses
  for each row execute function public.validate_story_sticker_response();

alter table public.story_poll_votes enable row level security;
alter table public.story_question_responses enable row level security;

drop policy if exists "Visible story participants can view poll votes" on public.story_poll_votes;
create policy "Visible story participants can view poll votes" on public.story_poll_votes
  for select using (exists (
    select 1 from public.stories s where s.id = story_id
      and s.expires_at > now()
      and (s.user_id = auth.uid() or s.audience = 'everyone'
        or public.is_close_friend(s.user_id))
  ));
drop policy if exists "Viewers can vote on visible story polls" on public.story_poll_votes;
create policy "Viewers can vote on visible story polls" on public.story_poll_votes
  for insert with check (
    auth.uid() = user_id and exists (
      select 1 from public.stories s where s.id = story_id
        and s.expires_at > now()
        and (s.user_id = auth.uid() or s.audience = 'everyone'
          or public.is_close_friend(s.user_id))
    )
  );
drop policy if exists "Viewers can change their story poll vote" on public.story_poll_votes;
create policy "Viewers can change their story poll vote" on public.story_poll_votes
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Viewers can remove their story poll vote" on public.story_poll_votes;
create policy "Viewers can remove their story poll vote" on public.story_poll_votes
  for delete using (auth.uid() = user_id);

drop policy if exists "Story owners and responders can view answers" on public.story_question_responses;
create policy "Story owners and responders can view answers" on public.story_question_responses
  for select using (
    auth.uid() = user_id or exists (
      select 1 from public.stories s where s.id = story_id
        and s.user_id = auth.uid() and s.expires_at > now()
    )
  );
drop policy if exists "Viewers can respond to visible story questions" on public.story_question_responses;
create policy "Viewers can respond to visible story questions" on public.story_question_responses
  for insert with check (
    auth.uid() = user_id and exists (
      select 1 from public.stories s where s.id = story_id
        and s.expires_at > now()
        and (s.user_id = auth.uid() or s.audience = 'everyone'
          or public.is_close_friend(s.user_id))
    )
  );
