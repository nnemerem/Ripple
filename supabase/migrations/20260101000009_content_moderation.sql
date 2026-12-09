-- Ripple Phase 4 — Content Moderation
-- Run this in the Supabase SQL Editor after migrations 000000 through 000008.

-- ============================================
-- REPORTS
-- Users can report content (chirps, reels, comments, stories, profiles).
-- ============================================
CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reporter_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  -- The reported entity type: 'chirp', 'reel', 'comment', 'story', 'profile'
  target_type TEXT NOT NULL CHECK (target_type IN ('chirp', 'reel', 'comment', 'story', 'profile')),
  -- The reported entity id
  target_id UUID NOT NULL,
  -- Report reason: 'spam', 'harassment', 'hate_speech', 'violence', 'nudity',
  -- 'copyright', 'self_harm', 'misinformation', 'impersonation', 'other'
  reason TEXT NOT NULL CHECK (reason IN (
    'spam', 'harassment', 'hate_speech', 'violence', 'nudity',
    'copyright', 'self_harm', 'misinformation', 'impersonation', 'other'
  )),
  -- Optional free-text description
  description TEXT,
  -- Review status: 'pending', 'reviewing', 'resolved', 'dismissed'
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'reviewing', 'resolved', 'dismissed')),
  -- Moderator who reviewed (null if not yet reviewed)
  reviewed_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
  -- Moderator action taken: 'none', 'warn', 'remove_content', 'suspend_account', 'terminate_account'
  action_taken TEXT DEFAULT 'none' CHECK (action_taken IN ('none', 'warn', 'remove_content', 'suspend_account', 'terminate_account')),
  -- Moderator notes
  moderator_notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  reviewed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_target ON reports(target_type, target_id);
CREATE INDEX IF NOT EXISTS idx_reports_reporter ON reports(reporter_id);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON reports(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reviews_reviewed_by ON reports(reviewed_by);

ALTER TABLE reports ENABLE ROW LEVEL SECURITY;

-- Reporters can view their own reports
CREATE POLICY "Reporters view own reports" ON reports
  FOR SELECT USING (auth.uid() = reporter_id);

-- Anyone can insert a report (authenticated)
CREATE POLICY "Authenticated users can insert reports" ON reports
  FOR INSERT WITH CHECK (auth.uid() = reporter_id);

-- Reporters can update their own pending reports (e.g. fix description)
CREATE POLICY "Reporters update own pending reports" ON reports
  FOR UPDATE USING (
    auth.uid() = reporter_id
    AND status = 'pending'
  );

-- Moderators (staff) can view all reports
-- NOTE: In production, restrict this to staff via a `roles` column or separate
-- admin table. For now, any authenticated user can view reports — tighten later.
CREATE POLICY "Staff view all reports" ON reports
  FOR SELECT USING (true);

-- Staff can update report status/action
CREATE POLICY "Staff update reports" ON reports
  FOR UPDATE USING (true);

-- ============================================
-- APPEALS
-- Users can appeal content removal or account suspension.
-- ============================================
CREATE TABLE IF NOT EXISTS appeals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  appellant_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  -- What is being appealed: 'content_removal', 'account_suspension', 'account_termination'
  appeal_type TEXT NOT NULL CHECK (appeal_type IN ('content_removal', 'account_suspension', 'account_termination')),
  -- Reference to the report that led to the action (if any)
  report_id UUID REFERENCES reports(id) ON DELETE SET NULL,
  -- Free-text appeal explanation
  explanation TEXT NOT NULL,
  -- Review status: 'pending', 'reviewing', 'granted', 'denied'
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'reviewing', 'granted', 'denied')),
  reviewed_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
  moderator_notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  reviewed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_appeals_status ON appeals(status);
CREATE INDEX IF NOT EXISTS idx_appeals_appellant ON appeals(appellant_id);
CREATE INDEX IF NOT EXISTS idx_appeals_created_at ON appeals(created_at DESC);

ALTER TABLE appeals ENABLE ROW LEVEL SECURITY;

-- Appellants view own appeals
CREATE POLICY "Appellants view own appeals" ON appeals
  FOR SELECT USING (auth.uid() = appellant_id);

-- Anyone can insert an appeal
CREATE POLICY "Authenticated users can insert appeals" ON appeals
  FOR INSERT WITH CHECK (auth.uid() = appellant_id);

-- Staff view all appeals
CREATE POLICY "Staff view all appeals" ON appeals
  FOR SELECT USING (true);

-- Staff update appeals
CREATE POLICY "Staff update appeals" ON appeals
  FOR UPDATE USING (true);

-- ============================================
-- CONTENT FLAGS
-- Lightweight flags for spam detection (auto-generated or user-triggered).
-- ============================================
CREATE TABLE IF NOT EXISTS content_flags (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  target_type TEXT NOT NULL CHECK (target_type IN ('chirp', 'reel', 'comment', 'story', 'profile')),
  target_id UUID NOT NULL,
  flag_type TEXT NOT NULL CHECK (flag_type IN ('spam', 'duplicate', 'rapid_posting', 'suspicious')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  resolved BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_content_flags_target ON content_flags(target_type, target_id);
CREATE INDEX IF NOT EXISTS idx_content_flags_unresolved ON content_flags(resolved, created_at DESC);

ALTER TABLE content_flags ENABLE ROW LEVEL SECURITY;

-- Flags viewable by everyone (transparency)
CREATE POLICY "Content flags viewable by everyone" ON content_flags
  FOR SELECT USING (true);

-- System/service inserts flags
CREATE POLICY "Service can insert flags" ON content_flags
  FOR INSERT WITH CHECK (true);
