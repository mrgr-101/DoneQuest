CREATE INDEX IF NOT EXISTS idx_profiles_xp_streak ON public.profiles (xp DESC, streak DESC);
CREATE INDEX IF NOT EXISTS idx_quests_user_id ON public.quests (user_id);

SELECT id, username, xp, level, streak
FROM public.profiles
ORDER BY xp DESC, streak DESC
LIMIT 5;

SELECT p.id, p.username, COUNT(q.id) AS total_quest
FROM public.profiles p
JOIN public.quests q ON q.user_id = p.id
GROUP BY p.id, p.username
ORDER BY total_quest DESC, p.username ASC
LIMIT 5;