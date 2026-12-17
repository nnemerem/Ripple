-- Move personal profile fields out of the publicly readable profile table.
-- The existing profile SELECT policy is intentionally public for usernames,
-- avatars and bios; RLS cannot hide selected columns on a per-row basis.

CREATE TABLE IF NOT EXISTS public.profile_private (
  user_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  email text,
  phone_number text,
  date_of_birth date,
  gender text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.profile_private (user_id, email, phone_number, date_of_birth, gender)
SELECT id, email, phone_number, date_of_birth, gender
FROM public.profiles
WHERE email IS NOT NULL
   OR phone_number IS NOT NULL
   OR date_of_birth IS NOT NULL
   OR gender IS NOT NULL
ON CONFLICT (user_id) DO UPDATE SET
  email = EXCLUDED.email,
  phone_number = EXCLUDED.phone_number,
  date_of_birth = EXCLUDED.date_of_birth,
  gender = EXCLUDED.gender,
  updated_at = now();

ALTER TABLE public.profile_private ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.profile_private FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.profile_private TO authenticated;

DROP POLICY IF EXISTS "Users can read own private profile fields" ON public.profile_private;
CREATE POLICY "Users can read own private profile fields" ON public.profile_private
  FOR SELECT USING (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users can create own private profile fields" ON public.profile_private;
CREATE POLICY "Users can create own private profile fields" ON public.profile_private
  FOR INSERT WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users can update own private profile fields" ON public.profile_private;
CREATE POLICY "Users can update own private profile fields" ON public.profile_private
  FOR UPDATE USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users can delete own private profile fields" ON public.profile_private;
CREATE POLICY "Users can delete own private profile fields" ON public.profile_private
  FOR DELETE USING (auth.uid() = user_id);

ALTER TABLE public.profiles
  DROP COLUMN IF EXISTS email,
  DROP COLUMN IF EXISTS phone_number,
  DROP COLUMN IF EXISTS date_of_birth,
  DROP COLUMN IF EXISTS gender;
