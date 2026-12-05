-- 1. Aktifkan RLS pada tabel utama
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "profiles_select_authenticated" ON public.profiles;
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
DROP POLICY IF EXISTS "quests_select_own" ON public.quests;
DROP POLICY IF EXISTS "quests_insert_own" ON public.quests;
DROP POLICY IF EXISTS "quests_update_own" ON public.quests;
DROP POLICY IF EXISTS "quests_delete_own" ON public.quests;
DROP POLICY IF EXISTS "friendships_select_involved" ON public.friendships;
DROP POLICY IF EXISTS "friendships_insert_requester" ON public.friendships;
DROP POLICY IF EXISTS "friendships_update_involved" ON public.friendships;
DROP POLICY IF EXISTS "friendships_update_recipient" ON public.friendships;
DROP POLICY IF EXISTS "friendships_delete_involved" ON public.friendships;

-- 2. Policies untuk public.profiles
-- Setiap user hanya boleh membaca profil miliknya sendiri.
-- Data publik untuk leaderboard/cari teman disediakan melalui RPC get_public_profiles.
CREATE POLICY "profiles_select_own"
ON public.profiles
FOR SELECT
TO authenticated
USING (auth.uid() = id);

-- User hanya bisa insert & update profil miliknya sendiri
CREATE POLICY "profiles_insert_own"
ON public.profiles
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_update_own"
ON public.profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

CREATE OR REPLACE FUNCTION public.prevent_profile_score_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF COALESCE(current_setting('donequest.awarding_xp', true), '') <> 'true'
     AND (
       NEW.xp IS DISTINCT FROM OLD.xp
     OR NEW.level IS DISTINCT FROM OLD.level
     OR NEW.streak IS DISTINCT FROM OLD.streak
       OR NEW.last_active_date IS DISTINCT FROM OLD.last_active_date
     ) THEN
    RAISE EXCEPTION 'PROFILE_PROGRESS_READ_ONLY';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prevent_profile_score_mutation ON public.profiles;
CREATE TRIGGER trg_prevent_profile_score_mutation
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE PROCEDURE public.prevent_profile_score_mutation();

-- 3. Policies untuk public.quests
-- User hanya bisa melihat, membuat, mengubah, dan menghapus quest miliknya sendiri
CREATE POLICY "quests_select_own"
ON public.quests
FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "quests_insert_own"
ON public.quests
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "quests_update_own"
ON public.quests
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "quests_delete_own"
ON public.quests
FOR DELETE
TO authenticated
USING (auth.uid() = user_id);

-- 4. Policies untuk public.friendships
-- User hanya bisa melihat atau mengubah relasi pertemanan yang melibatkan dirinya
CREATE POLICY "friendships_select_involved"
ON public.friendships
FOR SELECT
TO authenticated
USING (auth.uid() = user_id OR auth.uid() = friend_id);

CREATE POLICY "friendships_insert_requester"
ON public.friendships
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "friendships_update_recipient"
ON public.friendships
FOR UPDATE
TO authenticated
USING (auth.uid() = friend_id AND status = 'pending')
WITH CHECK (auth.uid() = friend_id AND status = 'accepted');

CREATE POLICY "friendships_delete_involved"
ON public.friendships
FOR DELETE
TO authenticated
USING (auth.uid() = user_id OR auth.uid() = friend_id);

CREATE OR REPLACE FUNCTION public.check_username_available(p_username TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT NOT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE LOWER(username) = LOWER(BTRIM(p_username))
  );
$$;

CREATE OR REPLACE FUNCTION public.get_email_for_username(p_username TEXT)
RETURNS VARCHAR
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT email
  FROM public.profiles
  WHERE LOWER(username) = LOWER(BTRIM(p_username))
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.get_public_profiles(profile_ids UUID[])
RETURNS TABLE(id UUID, username VARCHAR, level INT, xp INT, streak INT)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.id, p.username, p.level, p.xp, p.streak
  FROM public.profiles p
  WHERE p.id = ANY(profile_ids);
$$;

CREATE OR REPLACE FUNCTION public.find_profile_by_username(p_username TEXT)
RETURNS TABLE(id UUID, username VARCHAR)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.id, p.username
  FROM public.profiles p
  WHERE LOWER(p.username) = LOWER(BTRIM(p_username))
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION public.get_global_profiles(p_limit INT DEFAULT 50)
RETURNS TABLE(id UUID, username VARCHAR, level INT, xp INT)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.id, p.username, p.level, p.xp
  FROM public.profiles p
  ORDER BY p.xp DESC, p.username ASC
  LIMIT GREATEST(1, LEAST(COALESCE(p_limit, 50), 100));
$$;

CREATE OR REPLACE FUNCTION public.get_friend_profiles(p_user_id UUID)
RETURNS TABLE(id UUID, username VARCHAR, level INT, xp INT)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT p.id, p.username, p.level, p.xp
  FROM public.profiles p
  WHERE auth.uid() = p_user_id
    AND (
      p.id = p_user_id
     OR p.id IN (
       SELECT CASE
         WHEN f.user_id = p_user_id THEN f.friend_id
         ELSE f.user_id
       END
       FROM public.friendships f
       WHERE f.status = 'accepted'
         AND (f.user_id = p_user_id OR f.friend_id = p_user_id)
     )
    )
  ORDER BY p.xp DESC, p.username ASC;
$$;

REVOKE ALL ON FUNCTION public.check_username_available(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_email_for_username(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_public_profiles(UUID[]) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.find_profile_by_username(TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_global_profiles(INT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.get_friend_profiles(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.check_username_available(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_email_for_username(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_public_profiles(UUID[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.find_profile_by_username(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_global_profiles(INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_friend_profiles(UUID) TO authenticated;

CREATE OR REPLACE FUNCTION public.validate_friendship()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.user_id = NEW.friend_id THEN
    RAISE EXCEPTION 'FRIENDSHIP_SELF_NOT_ALLOWED';
  END IF;

  IF TG_OP = 'UPDATE'
     AND (NEW.user_id IS DISTINCT FROM OLD.user_id
          OR NEW.friend_id IS DISTINCT FROM OLD.friend_id) THEN
    RAISE EXCEPTION 'FRIENDSHIP_PARTICIPANTS_READ_ONLY';
  END IF;

  IF TG_OP = 'INSERT'
     AND EXISTS (
       SELECT 1
       FROM public.friendships f
       WHERE (f.user_id = NEW.friend_id AND f.friend_id = NEW.user_id)
          OR (f.user_id = NEW.user_id AND f.friend_id = NEW.friend_id)
     ) THEN
    RAISE EXCEPTION 'FRIENDSHIP_ALREADY_EXISTS';
  END IF;

  IF NEW.status NOT IN ('pending', 'accepted') THEN
    RAISE EXCEPTION 'INVALID_FRIENDSHIP_STATUS';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validate_friendship_insert ON public.friendships;
CREATE TRIGGER trg_validate_friendship_insert
  BEFORE INSERT ON public.friendships
  FOR EACH ROW
  EXECUTE PROCEDURE public.validate_friendship();

DROP TRIGGER IF EXISTS trg_validate_friendship_update ON public.friendships;
CREATE TRIGGER trg_validate_friendship_update
  BEFORE UPDATE ON public.friendships
  FOR EACH ROW
  EXECUTE PROCEDURE public.validate_friendship();