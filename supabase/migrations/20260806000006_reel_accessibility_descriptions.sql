-- Optional creator-written visual descriptions for screen-reader users.
alter table public.reels
  add column if not exists accessibility_description text;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'reels_accessibility_description_length_check'
      and conrelid = 'public.reels'::regclass
  ) then
    alter table public.reels
      add constraint reels_accessibility_description_length_check
      check (
        accessibility_description is null
        or char_length(accessibility_description) <= 500
      );
  end if;
end
$$;

comment on column public.reels.accessibility_description is
  'Optional creator-written visual description exposed to assistive technologies.';
