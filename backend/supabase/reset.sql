DROP TABLE IF EXISTS public.friendships CASCADE;
DROP TABLE IF EXISTS public.quests CASCADE;
DROP TABLE IF EXISTS public.profiles CASCADE;
DELETE FROM auth.identities;
DELETE FROM auth.users;