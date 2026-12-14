-- Lightweight, short-lived typing state scoped to public chirps and reels.
create table if not exists public.comment_typing_indicators (
  content_type text not null check (content_type in ('chirp', 'reel')),
  content_id uuid not null,
  user_id uuid not null references public.profiles(id) on delete cascade,
  updated_at timestamptz not null default now(),
  indicator_text text not null default 'is typing...',
  indicator_emoji text not null default '',
  indicator_animation text not null default 'dots',
  indicator_color text not null default '#FF6B35',
  primary key (content_type, content_id, user_id),
  check (char_length(indicator_text) between 1 and 40),
  check (char_length(indicator_emoji) <= 8),
  check (indicator_animation in ('dots', 'pulse', 'none')),
  check (indicator_color ~ '^#[0-9A-Fa-f]{6}$')
);

create index if not exists comment_typing_content_updated_idx
  on public.comment_typing_indicators(content_type, content_id, updated_at desc);

alter table public.comment_typing_indicators enable row level security;

drop policy if exists "Signed-in users can view comment typing" on public.comment_typing_indicators;
create policy "Signed-in users can view comment typing"
  on public.comment_typing_indicators for select
  using (
    auth.uid() is not null
    and (
      (content_type = 'chirp' and exists (select 1 from public.posts where id = content_id))
      or (content_type = 'reel' and exists (select 1 from public.reels where id = content_id))
    )
  );

drop policy if exists "Users can publish own comment typing" on public.comment_typing_indicators;
create policy "Users can publish own comment typing"
  on public.comment_typing_indicators for insert
  with check (
    auth.uid() = user_id
    and (
      (content_type = 'chirp' and exists (select 1 from public.posts where id = content_id))
      or (content_type = 'reel' and exists (select 1 from public.reels where id = content_id))
    )
  );

drop policy if exists "Users can update own comment typing" on public.comment_typing_indicators;
create policy "Users can update own comment typing"
  on public.comment_typing_indicators for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can clear own comment typing" on public.comment_typing_indicators;
create policy "Users can clear own comment typing"
  on public.comment_typing_indicators for delete
  using (auth.uid() = user_id);
