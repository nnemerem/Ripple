create table if not exists public.story_reactions (
  story_id uuid not null references public.stories(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  emoji text not null check (emoji in ('❤️', '😂', '😍', '😮', '😢', '🔥', '👏', '🫶')),
  created_at timestamptz not null default now(),
  primary key (story_id, user_id)
);

create index if not exists story_reactions_story_created_idx
  on public.story_reactions(story_id, created_at desc);
alter table public.story_reactions enable row level security;

drop policy if exists "Story participants can view reactions" on public.story_reactions;
create policy "Story participants can view reactions" on public.story_reactions
  for select using (
    auth.uid() = user_id or exists (
      select 1 from public.stories s
      where s.id = story_id and s.user_id = auth.uid()
    )
  );

drop policy if exists "Users can react to visible stories" on public.story_reactions;
create policy "Users can react to visible stories" on public.story_reactions
  for insert with check (
    auth.uid() = user_id and exists (
      select 1 from public.stories s where s.id = story_id
    )
  );

drop policy if exists "Users can change own story reaction" on public.story_reactions;
create policy "Users can change own story reaction" on public.story_reactions
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users can remove own story reaction" on public.story_reactions;
create policy "Users can remove own story reaction" on public.story_reactions
  for delete using (auth.uid() = user_id);
