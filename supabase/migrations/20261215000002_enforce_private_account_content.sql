-- Enforce private-account visibility at the database layer. The earlier
-- is_private migration added a setting but left broad SELECT policies in place.
-- Apply after all migrations through 20261215000001.

CREATE OR REPLACE FUNCTION public.can_view_profile_content(p_owner_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT CASE
    WHEN p_owner_id IS NULL THEN false
    WHEN p_owner_id = auth.uid() THEN true
    ELSE
      NOT EXISTS (
        SELECT 1
        FROM public.blocked_accounts block_edge
        WHERE (block_edge.blocker_id = p_owner_id AND block_edge.blocked_id = auth.uid())
           OR (block_edge.blocker_id = auth.uid() AND block_edge.blocked_id = p_owner_id)
      )
      AND EXISTS (
        SELECT 1
        FROM public.profiles owner_profile
        WHERE owner_profile.id = p_owner_id
          AND (
            owner_profile.is_private = false
            OR EXISTS (
              SELECT 1
              FROM public.follows accepted_follow
              WHERE accepted_follow.follower_id = auth.uid()
                AND accepted_follow.following_id = p_owner_id
            )
          )
      )
  END;
$$;

CREATE OR REPLACE FUNCTION public.can_view_post(p_post_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.posts post_row
    WHERE post_row.id = p_post_id
      AND public.can_view_profile_content(post_row.user_id)
  );
$$;

CREATE OR REPLACE FUNCTION public.can_view_reel(p_reel_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.reels reel_row
    WHERE reel_row.id = p_reel_id
      AND public.can_view_profile_content(reel_row.user_id)
  );
$$;

CREATE OR REPLACE FUNCTION public.can_view_post_comment(p_comment_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.post_comments comment_row
    WHERE comment_row.id = p_comment_id
      AND public.can_view_post(comment_row.post_id)
  );
$$;

CREATE OR REPLACE FUNCTION public.can_view_reel_comment(p_comment_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.reel_comments comment_row
    WHERE comment_row.id = p_comment_id
      AND public.can_view_reel(comment_row.reel_id)
  );
$$;

REVOKE ALL ON FUNCTION public.can_view_profile_content(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.can_view_post(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.can_view_reel(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.can_view_post_comment(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.can_view_reel_comment(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.can_view_profile_content(uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_view_post(uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_view_reel(uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_view_post_comment(uuid) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_view_reel_comment(uuid) TO anon, authenticated;

-- Primary media rows.
DROP POLICY IF EXISTS "Posts are viewable by everyone" ON public.posts;
CREATE POLICY "Posts visible to account audience" ON public.posts
  FOR SELECT USING (public.can_view_profile_content(user_id));

DROP POLICY IF EXISTS "Reels are viewable by everyone" ON public.reels;
CREATE POLICY "Reels visible to account audience" ON public.reels
  FOR SELECT USING (public.can_view_profile_content(user_id));

DROP POLICY IF EXISTS "Stories are viewable by everyone" ON public.stories;
DROP POLICY IF EXISTS "Stories are viewable by audience" ON public.stories;
CREATE POLICY "Stories visible to account audience" ON public.stories
  FOR SELECT USING (
    expires_at > now()
    AND public.can_view_profile_content(user_id)
    AND (
      audience = 'everyone'
      OR user_id = auth.uid()
      OR public.is_close_friend(user_id)
    )
  );

-- Comments and reaction/like summaries must not reveal private media activity.
DROP POLICY IF EXISTS "Post comments viewable by everyone" ON public.post_comments;
CREATE POLICY "Post comments visible with parent post" ON public.post_comments
  FOR SELECT USING (public.can_view_post(post_id));
DROP POLICY IF EXISTS "Users can comment on posts" ON public.post_comments;
CREATE POLICY "Users can comment on visible posts" ON public.post_comments
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_post(post_id)
  );

DROP POLICY IF EXISTS "Reel comments viewable by everyone" ON public.reel_comments;
CREATE POLICY "Reel comments visible with parent reel" ON public.reel_comments
  FOR SELECT USING (public.can_view_reel(reel_id));
DROP POLICY IF EXISTS "Users can comment on reels" ON public.reel_comments;
CREATE POLICY "Users can comment on visible reels" ON public.reel_comments
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_reel(reel_id)
  );

DROP POLICY IF EXISTS "Post likes viewable by everyone" ON public.post_likes;
CREATE POLICY "Post likes visible with parent post" ON public.post_likes
  FOR SELECT USING (public.can_view_post(post_id));
DROP POLICY IF EXISTS "Users can like posts" ON public.post_likes;
CREATE POLICY "Users can like visible posts" ON public.post_likes
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_post(post_id)
  );

DROP POLICY IF EXISTS "Reel likes viewable by everyone" ON public.reel_likes;
CREATE POLICY "Reel likes visible with parent reel" ON public.reel_likes
  FOR SELECT USING (public.can_view_reel(reel_id));
DROP POLICY IF EXISTS "Users can like reels" ON public.reel_likes;
CREATE POLICY "Users can like visible reels" ON public.reel_likes
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_reel(reel_id)
  );

-- Comment reactions/likes use helper functions so direct table queries receive
-- the same audience restrictions as embedded comment counts.
DROP POLICY IF EXISTS "Post comment likes viewable by everyone" ON public.post_comment_likes;
CREATE POLICY "Post comment likes visible with comment" ON public.post_comment_likes
  FOR SELECT USING (public.can_view_post_comment(post_comment_id));
DROP POLICY IF EXISTS "Users can like own post comments" ON public.post_comment_likes;
CREATE POLICY "Users can like visible post comments" ON public.post_comment_likes
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_post_comment(post_comment_id)
  );

DROP POLICY IF EXISTS "Reel comment likes viewable by everyone" ON public.reel_comment_likes;
CREATE POLICY "Reel comment likes visible with comment" ON public.reel_comment_likes
  FOR SELECT USING (public.can_view_reel_comment(reel_comment_id));
DROP POLICY IF EXISTS "Users can like own reel comments" ON public.reel_comment_likes;
CREATE POLICY "Users can like visible reel comments" ON public.reel_comment_likes
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_reel_comment(reel_comment_id)
  );

DROP POLICY IF EXISTS "Post comment reactions viewable by everyone" ON public.post_comment_reactions;
CREATE POLICY "Post comment reactions visible with comment" ON public.post_comment_reactions
  FOR SELECT USING (public.can_view_post_comment(comment_id));
DROP POLICY IF EXISTS "Users can add post comment reactions" ON public.post_comment_reactions;
CREATE POLICY "Users can react to visible post comments" ON public.post_comment_reactions
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_post_comment(comment_id)
  );
DROP POLICY IF EXISTS "Users can update their post comment reaction" ON public.post_comment_reactions;
CREATE POLICY "Users can update reaction on visible post comment" ON public.post_comment_reactions
  FOR UPDATE
  USING (auth.uid() = user_id AND public.can_view_post_comment(comment_id))
  WITH CHECK (auth.uid() = user_id AND public.can_view_post_comment(comment_id));

DROP POLICY IF EXISTS "Reel comment reactions viewable by everyone" ON public.reel_comment_reactions;
CREATE POLICY "Reel comment reactions visible with comment" ON public.reel_comment_reactions
  FOR SELECT USING (public.can_view_reel_comment(comment_id));
DROP POLICY IF EXISTS "Users can add reel comment reactions" ON public.reel_comment_reactions;
CREATE POLICY "Users can react to visible reel comments" ON public.reel_comment_reactions
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_reel_comment(comment_id)
  );
DROP POLICY IF EXISTS "Users can update their reel comment reaction" ON public.reel_comment_reactions;
CREATE POLICY "Users can update reaction on visible reel comment" ON public.reel_comment_reactions
  FOR UPDATE
  USING (auth.uid() = user_id AND public.can_view_reel_comment(comment_id))
  WITH CHECK (auth.uid() = user_id AND public.can_view_reel_comment(comment_id));

-- Reposts are not a side door into private post/reel activity.
DROP POLICY IF EXISTS "Post reposts viewable by everyone" ON public.post_reposts;
CREATE POLICY "Post reposts visible with parent post" ON public.post_reposts
  FOR SELECT USING (public.can_view_post(post_id));
DROP POLICY IF EXISTS "Users can repost posts" ON public.post_reposts;
CREATE POLICY "Users can repost visible posts" ON public.post_reposts
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_post(post_id)
  );

DROP POLICY IF EXISTS "Reel reposts viewable by everyone" ON public.reel_reposts;
CREATE POLICY "Reel reposts visible with parent reel" ON public.reel_reposts
  FOR SELECT USING (public.can_view_reel(reel_id));
DROP POLICY IF EXISTS "Users can repost reels" ON public.reel_reposts;
CREATE POLICY "Users can repost visible reels" ON public.reel_reposts
  FOR INSERT WITH CHECK (
    auth.uid() = user_id AND public.can_view_reel(reel_id)
  );
