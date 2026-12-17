-- Sparrow security hardening: moderation data must never be visible or
-- editable by ordinary signed-in users. Apply after 20260101000009_content_moderation.sql.
-- Moderator assignments are intentionally managed with trusted SQL/service-role
-- access only; this app exposes no self-service role-grant path.

CREATE TABLE IF NOT EXISTS public.sparrow_moderators (
  user_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  granted_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.sparrow_moderators ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.is_sparrow_moderator()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.sparrow_moderators moderator
    WHERE moderator.user_id = auth.uid()
  );
$$;

REVOKE ALL ON FUNCTION public.is_sparrow_moderator() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_sparrow_moderator() TO anon, authenticated;

-- Reports: reporters retain access to their own report rows; only explicitly
-- assigned moderators can inspect the global queue or change review decisions.
DROP POLICY IF EXISTS "Staff view all reports" ON public.reports;
DROP POLICY IF EXISTS "Reporters update own pending reports" ON public.reports;
DROP POLICY IF EXISTS "Staff update reports" ON public.reports;
DROP POLICY IF EXISTS "Moderators view reports" ON public.reports;
DROP POLICY IF EXISTS "Moderators update reports" ON public.reports;

CREATE POLICY "Moderators view reports" ON public.reports
  FOR SELECT USING (public.is_sparrow_moderator());
CREATE POLICY "Moderators update reports" ON public.reports
  FOR UPDATE
  USING (public.is_sparrow_moderator())
  WITH CHECK (public.is_sparrow_moderator());

-- Appeals follow the same separation: an appellant may view their own appeal,
-- while global triage and status changes require a moderator assignment.
DROP POLICY IF EXISTS "Staff view all appeals" ON public.appeals;
DROP POLICY IF EXISTS "Staff update appeals" ON public.appeals;
DROP POLICY IF EXISTS "Moderators view appeals" ON public.appeals;
DROP POLICY IF EXISTS "Moderators update appeals" ON public.appeals;

CREATE POLICY "Moderators view appeals" ON public.appeals
  FOR SELECT USING (public.is_sparrow_moderator());
CREATE POLICY "Moderators update appeals" ON public.appeals
  FOR UPDATE
  USING (public.is_sparrow_moderator())
  WITH CHECK (public.is_sparrow_moderator());

-- Content flags are internal signals, not public transparency data. The
-- Supabase service role can still manage these rows because it bypasses RLS.
DROP POLICY IF EXISTS "Content flags viewable by everyone" ON public.content_flags;
DROP POLICY IF EXISTS "Service can insert flags" ON public.content_flags;
