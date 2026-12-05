-- 1. Aktifkan RLS pada tabel utama
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;

-- 2. Policies untuk public.profiles
-- User login bisa membaca profil (dibutuhkan untuk leaderboard / cari teman)
CREATE POLICY "profiles_select_authenticated"
ON public.profiles
FOR SELECT
TO authenticated
USING (true);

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

CREATE POLICY "friendships_update_involved"
ON public.friendships
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id OR auth.uid() = friend_id)
WITH CHECK (auth.uid() = user_id OR auth.uid() = friend_id);

CREATE POLICY "friendships_delete_involved"
ON public.friendships
FOR DELETE
TO authenticated
USING (auth.uid() = user_id OR auth.uid() = friend_id);