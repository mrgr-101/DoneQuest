CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  avatar_url TEXT,
  xp INT DEFAULT 0,
  level INT DEFAULT 1,
  streak INT DEFAULT 0,
  last_active_date DATE DEFAULT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.profiles
  ALTER COLUMN last_active_date SET DEFAULT NULL;

CREATE TABLE IF NOT EXISTS public.quests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title VARCHAR(150) NOT NULL,
  description TEXT,
  category VARCHAR(50) DEFAULT 'General',
  difficulty VARCHAR(20) DEFAULT 'Easy',
  xp_reward INT DEFAULT 20,
  is_daily BOOLEAN DEFAULT FALSE,
  status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed')),
  is_completed BOOLEAN DEFAULT FALSE,
  completed_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  daily_quest_date DATE,
  quest_source TEXT NOT NULL DEFAULT 'custom'
    CHECK (quest_source IN ('custom', 'system_daily'))
);

ALTER TABLE public.quests 
ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'pending' 
CHECK (status IN ('pending', 'in_progress', 'completed'));


-- Penanda tanggal untuk membedakan Daily Quest setiap hari.
ALTER TABLE public.quests
  ADD COLUMN IF NOT EXISTS daily_quest_date DATE;

ALTER TABLE public.quests
  ADD COLUMN IF NOT EXISTS quest_source TEXT NOT NULL DEFAULT 'custom'
  CHECK (quest_source IN ('custom', 'system_daily'));

-- Satu judul Daily Quest sistem hanya boleh muncul sekali per user per tanggal.
CREATE UNIQUE INDEX IF NOT EXISTS uq_daily_quest_user_date_title
  ON public.quests (user_id, daily_quest_date, title)
  WHERE daily_quest_date IS NOT NULL
    AND quest_source = 'system_daily';

-- Membuat tepat 5 Daily Quest standar untuk setiap user pada tanggal tertentu.
-- Aman dipanggil berulang kali: quest yang sudah ada tidak akan diduplikasi.
CREATE OR REPLACE FUNCTION public.generate_daily_quests(
  p_date DATE DEFAULT ((NOW() AT TIME ZONE 'Asia/Jakarta')::DATE)
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.quests (
    user_id,
    title,
    description,
    category,
    difficulty,
    xp_reward,
    is_daily,
    status,
    is_completed,
    created_at,
    daily_quest_date,
    quest_source
  )
  SELECT
    p.id,
    q.title,
    q.description,
    q.category,
    q.difficulty,
    q.xp_reward,
    TRUE,
    'pending',
    FALSE,
    (p_date::TIMESTAMP AT TIME ZONE 'Asia/Jakarta'),
    p_date,
    'system_daily'
  FROM public.profiles p
  CROSS JOIN (
    VALUES
      ('Minum Air Putih 2 Liter',
       'Memenuhi target hidrasi harian dengan minum air putih secara bertahap.',
       'Health', 'Easy', 20),
      ('Rapikan Tempat Tidur',
       'Merapikan tempat tidur setelah bangun pagi.',
       'Productivity', 'Easy', 20),
      ('Olahraga Ringan 20 Menit',
       'Melakukan aktivitas fisik ringan selama minimal 20 menit.',
       'Fitness', 'Medium', 30),
      ('Belajar atau Membaca 15 Menit',
       'Meluangkan waktu minimal 15 menit untuk belajar atau membaca.',
       'Learning', 'Medium', 30),
      ('Menulis Jurnal 5 Menit',
       'Mencatat kegiatan, evaluasi singkat, atau rencana harian.',
       'Mindset', 'Easy', 20)
  ) AS q(title, description, category, difficulty, xp_reward)
  ON CONFLICT (user_id, daily_quest_date, title)
    WHERE daily_quest_date IS NOT NULL
      AND quest_source = 'system_daily'
  DO NOTHING;
END;
$$;

CREATE TABLE IF NOT EXISTS public.friendships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  friend_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  status VARCHAR(20) DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, friend_id)
);

ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.quests DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.friendships DISABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  requested_username TEXT;
BEGIN
  requested_username := BTRIM(COALESCE(NEW.raw_user_meta_data->>'username', split_part(NEW.email, '@', 1)));

  IF requested_username = '' THEN
    requested_username := split_part(NEW.email, '@', 1);
  END IF;

  INSERT INTO public.profiles (id, username, email, xp, level, streak, last_active_date)
  VALUES (NEW.id, requested_username, NEW.email, 0, 1, 0, NULL)
  ON CONFLICT (id) DO UPDATE
  SET username = EXCLUDED.username,
      email = EXCLUDED.email;

  -- Pastikan akun baru langsung memiliki 5 Daily Quest hari ini.
  PERFORM public.generate_daily_quests();

  RETURN NEW;
EXCEPTION
  WHEN unique_violation THEN
    RAISE EXCEPTION 'USERNAME_ALREADY_USED';
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

CREATE OR REPLACE FUNCTION public.enforce_daily_custom_quest_xp_cap()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  earned_today INT;
  remaining_xp INT;
  daily_cap CONSTANT INT := 150;
  is_new_completion BOOLEAN;
BEGIN
  IF NEW.user_id IS NULL THEN
    RAISE EXCEPTION 'QUEST_USER_REQUIRED';
  END IF;

  PERFORM 1 FROM public.profiles WHERE id = NEW.user_id FOR UPDATE;

  is_new_completion :=
    NEW.is_daily = FALSE
    AND (NEW.status = 'completed' OR NEW.is_completed = TRUE)
    AND (
      TG_OP = 'INSERT'
      OR (OLD.status IS DISTINCT FROM 'completed' AND OLD.is_completed IS DISTINCT FROM TRUE)
    );

  IF is_new_completion THEN
    NEW.status := 'completed';
    NEW.is_completed := TRUE;

    IF NEW.completed_at IS NULL THEN
      NEW.completed_at := NOW();
    END IF;

    IF DATE(NEW.completed_at AT TIME ZONE 'Asia/Jakarta') =
       DATE(NOW() AT TIME ZONE 'Asia/Jakarta') THEN
      SELECT COALESCE(SUM(q.xp_reward), 0)
      INTO earned_today
      FROM public.quests q
      WHERE q.user_id = NEW.user_id
        AND q.is_daily = FALSE
        AND (q.status = 'completed' OR q.is_completed = TRUE)
        AND DATE(q.completed_at AT TIME ZONE 'Asia/Jakarta') =
            DATE(NOW() AT TIME ZONE 'Asia/Jakarta')
        AND (TG_OP = 'INSERT' OR q.id <> OLD.id);

      remaining_xp := GREATEST(0, daily_cap - earned_today);
      NEW.xp_reward := LEAST(GREATEST(NEW.xp_reward, 0), remaining_xp);
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_cap_custom_quest_xp_insert ON public.quests;
CREATE TRIGGER trg_cap_custom_quest_xp_insert
  BEFORE INSERT ON public.quests
  FOR EACH ROW
  EXECUTE PROCEDURE public.enforce_daily_custom_quest_xp_cap();

DROP TRIGGER IF EXISTS trg_cap_custom_quest_xp_update ON public.quests;
CREATE TRIGGER trg_cap_custom_quest_xp_update
  BEFORE UPDATE ON public.quests
  FOR EACH ROW
  EXECUTE PROCEDURE public.enforce_daily_custom_quest_xp_cap();

CREATE OR REPLACE FUNCTION public.award_completed_quest()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  became_completed BOOLEAN;
  stopped_completed BOOLEAN;
  today DATE := (NOW() AT TIME ZONE 'Asia/Jakarta')::DATE;
BEGIN
  became_completed :=
    (NEW.status = 'completed' OR NEW.is_completed = TRUE)
    AND (
      (
        TG_OP = 'UPDATE'
        AND (OLD.status IS DISTINCT FROM 'completed' AND OLD.is_completed IS DISTINCT FROM TRUE)
      )
      OR (
        TG_OP = 'INSERT'
        AND NEW.completed_at IS NOT NULL
        AND DATE(NEW.completed_at AT TIME ZONE 'Asia/Jakarta') =
            DATE(NOW() AT TIME ZONE 'Asia/Jakarta')
      )
    );

  stopped_completed :=
    TG_OP = 'UPDATE'
    AND (OLD.status = 'completed' OR OLD.is_completed = TRUE)
    AND OLD.completed_at IS NOT NULL
    AND DATE(OLD.completed_at AT TIME ZONE 'Asia/Jakarta') =
        DATE(NOW() AT TIME ZONE 'Asia/Jakarta')
    AND (NEW.status IS DISTINCT FROM 'completed' AND NEW.is_completed IS DISTINCT FROM TRUE);

  IF became_completed THEN
    PERFORM set_config('donequest.awarding_xp', 'true', true);
    UPDATE public.profiles
    SET xp = GREATEST(0, COALESCE(xp, 0) + GREATEST(NEW.xp_reward, 0)),
        level = FLOOR(GREATEST(0, COALESCE(xp, 0) + GREATEST(NEW.xp_reward, 0)) / 100.0)::INT + 1,
        streak = CASE
          WHEN last_active_date = today THEN streak
          WHEN last_active_date = today - 1 THEN COALESCE(streak, 0) + 1
          ELSE 1
        END,
        last_active_date = today
    WHERE id = NEW.user_id;
  ELSIF stopped_completed THEN
    PERFORM set_config('donequest.awarding_xp', 'true', true);
    UPDATE public.profiles
    SET xp = GREATEST(0, COALESCE(xp, 0) - GREATEST(OLD.xp_reward, 0)),
        level = FLOOR(GREATEST(0, COALESCE(xp, 0) - GREATEST(OLD.xp_reward, 0)) / 100.0)::INT + 1
    WHERE id = OLD.user_id;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_award_completed_quest_insert ON public.quests;
CREATE TRIGGER trg_award_completed_quest_insert
  AFTER INSERT ON public.quests
  FOR EACH ROW
  EXECUTE PROCEDURE public.award_completed_quest();

DROP TRIGGER IF EXISTS trg_award_completed_quest_update ON public.quests;
CREATE TRIGGER trg_award_completed_quest_update
  AFTER UPDATE ON public.quests
  FOR EACH ROW
  EXECUTE PROCEDURE public.award_completed_quest();

CREATE INDEX IF NOT EXISTS idx_profiles_xp_streak ON public.profiles (xp DESC, streak DESC);
CREATE INDEX IF NOT EXISTS idx_quests_user_id ON public.quests (user_id);
CREATE INDEX IF NOT EXISTS idx_quests_status_created ON public.quests (status, created_at);
