-- Ripple Phase 4 — Hidden Words & Comment Filters
-- Run this in the Supabase SQL Editor after migrations 000000 through 000006.

-- ============================================
-- HIDDEN WORDS
-- Words/phrases the current user wants to filter
-- out of comments and message requests.
-- ============================================
CREATE TABLE IF NOT EXISTS hidden_words (
  id UUID DEFAULT GEN_RANDOM_UUID() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  word TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, word)
);

CREATE INDEX IF NOT EXISTS idx_hidden_words_user ON hidden_words(user_id);

ALTER TABLE hidden_words ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Hidden words viewable by owner" ON hidden_words
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can add hidden words" ON hidden_words
  FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can remove hidden words" ON hidden_words
  FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- COMMENT FILTERS
-- Controls who can comment on the current user's
-- posts and reels. filter_type: 'everyone' |
-- 'people_you_follow' | 'followers_only'.
-- ============================================
CREATE TABLE IF NOT EXISTS comment_filters (
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE PRIMARY KEY,
  filter_type TEXT NOT NULL DEFAULT 'everyone',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE comment_filters ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Comment filters viewable by owner" ON comment_filters
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can upsert comment filters" ON comment_filters
  FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update comment filters" ON comment_filters
  FOR UPDATE USING (auth.uid() = user_id);

-- Also add comment_filters preference column to profiles for fast reads
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS comment_filter_type TEXT NOT NULL DEFAULT 'everyone';

CREATE INDEX IF NOT EXISTS idx_profiles_comment_filter_type ON profiles(comment_filter_type);
