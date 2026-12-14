-- Let a sender customize the typing label shown to conversation participants.
alter table public.typing_indicators
  add column if not exists indicator_text text not null default 'is typing...',
  add column if not exists indicator_emoji text not null default '',
  add column if not exists indicator_animation text not null default 'dots';

alter table public.typing_indicators
  drop constraint if exists typing_indicators_text_length_check,
  add constraint typing_indicators_text_length_check
    check (char_length(indicator_text) between 1 and 40),
  drop constraint if exists typing_indicators_emoji_length_check,
  add constraint typing_indicators_emoji_length_check
    check (char_length(indicator_emoji) <= 8),
  drop constraint if exists typing_indicators_animation_check,
  add constraint typing_indicators_animation_check
    check (indicator_animation in ('dots', 'pulse', 'none'));
