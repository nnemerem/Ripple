-- Ripple Phase 4 — Message reactions
-- Run this in the Supabase SQL Editor after migrations 000000 through 000007.

-- ============================================
-- MESSAGE REACTIONS
-- One emoji reaction per user per message.
-- ============================================
CREATE TABLE IF NOT EXISTS message_reactions (
  message_id UUID REFERENCES messages(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  emoji TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (message_id, user_id, emoji)
);

CREATE INDEX IF NOT EXISTS idx_message_reactions_message_id ON message_reactions(message_id);
CREATE INDEX IF NOT EXISTS idx_message_reactions_user_id ON message_reactions(user_id);

ALTER TABLE message_reactions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Message reactions viewable by conversation participants" ON message_reactions
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM conversation_participants cp
      JOIN messages m ON m.conversation_id = cp.conversation_id
      WHERE m.id = message_reactions.message_id AND cp.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can add own reactions" ON message_reactions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can remove own reactions" ON message_reactions
  FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- TYPING INDICATORS (presence)
-- Tracks who is currently typing in which conversation.
-- Rows are short-lived (clients upsert on keystroke, TTL cleans up).
-- ============================================
CREATE TABLE IF NOT EXISTS typing_indicators (
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (conversation_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_typing_indicators_conversation ON typing_indicators(conversation_id);
CREATE INDEX IF NOT EXISTS idx_typing_indicators_updated_at ON typing_indicators(updated_at DESC);

ALTER TABLE typing_indicators ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Typing indicators viewable by participants" ON typing_indicators
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM conversation_participants cp
      WHERE cp.conversation_id = typing_indicators.conversation_id AND cp.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can set own typing status" ON typing_indicators
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own typing status" ON typing_indicators
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own typing status" ON typing_indicators
  FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- MESSAGE EDIT SUPPORT
-- messages table already exists; adding edited_at column.
-- ============================================
ALTER TABLE messages
  ADD COLUMN IF NOT EXISTS edited_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_messages_edited_at ON messages(edited_at);

-- ============================================
-- GROUP CONVERSATIONS
-- conversations table already exists; adding is_group and group metadata.
-- ============================================
ALTER TABLE conversations
  ADD COLUMN IF NOT EXISTS is_group BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE conversations
  ADD COLUMN IF NOT EXISTS group_name TEXT;

ALTER TABLE conversations
  ADD COLUMN IF NOT EXISTS group_avatar_url TEXT;

ALTER TABLE conversations
  ADD COLUMN IF NOT EXISTS group_owner_id UUID REFERENCES profiles(id);

CREATE INDEX IF NOT EXISTS idx_conversations_is_group ON conversations(is_group);

-- ============================================
-- MESSAGE REPLIES
-- messages table already exists; adding reply_to column.
-- ============================================
ALTER TABLE messages
  ADD COLUMN IF NOT EXISTS reply_to UUID REFERENCES messages(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_messages_reply_to ON messages(reply_to);
