create table if not exists public.profile_reviews (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  reviewer_id uuid not null references public.profiles(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  body text not null default '' check (char_length(body) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profile_reviews_no_self check (profile_id <> reviewer_id),
  unique (profile_id, reviewer_id)
);

create index if not exists profile_reviews_profile_created_idx
  on public.profile_reviews(profile_id, created_at desc);

create table if not exists public.profile_review_helpful_votes (
  review_id uuid not null references public.profile_reviews(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (review_id, user_id)
);

alter table public.profile_reviews enable row level security;
alter table public.profile_review_helpful_votes enable row level security;

drop policy if exists "Profile reviews are publicly readable" on public.profile_reviews;
create policy "Profile reviews are publicly readable" on public.profile_reviews
  for select using (true);
drop policy if exists "Signed-in users can review other profiles" on public.profile_reviews;
create policy "Signed-in users can review other profiles" on public.profile_reviews
  for insert with check (auth.uid() = reviewer_id and auth.uid() <> profile_id);
drop policy if exists "Reviewers can edit their own review" on public.profile_reviews;
create policy "Reviewers can edit their own review" on public.profile_reviews
  for update using (auth.uid() = reviewer_id and auth.uid() <> profile_id)
  with check (auth.uid() = reviewer_id and auth.uid() <> profile_id);
drop policy if exists "Reviewers can delete their own review" on public.profile_reviews;
create policy "Reviewers can delete their own review" on public.profile_reviews
  for delete using (auth.uid() = reviewer_id);

drop policy if exists "Helpful votes are readable" on public.profile_review_helpful_votes;
create policy "Helpful votes are readable" on public.profile_review_helpful_votes
  for select using (true);
drop policy if exists "Users can mark reviews helpful once" on public.profile_review_helpful_votes;
create policy "Users can mark reviews helpful once" on public.profile_review_helpful_votes
  for insert with check (
    auth.uid() = user_id and exists (
      select 1 from public.profile_reviews r
      where r.id = review_id
        and r.reviewer_id <> auth.uid()
        and r.profile_id <> auth.uid()
    )
  );
drop policy if exists "Users can remove helpful votes" on public.profile_review_helpful_votes;
create policy "Users can remove helpful votes" on public.profile_review_helpful_votes
  for delete using (auth.uid() = user_id);
