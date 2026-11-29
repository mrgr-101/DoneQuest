-- Judul: Top 5 User Berdasarkan XP dan Streak
-- Pertanyaan: Siapa 5 user dengan pencapaian tertinggi yang layak
-- masuk leaderboard atau mendapat apresiasi? (jika XP sama, yang streak-nya
-- lebih panjang diprioritaskan)
SELECT id, username, xp, level, streak
FROM public.profiles
ORDER BY xp DESC, streak DESC
LIMIT 5;

-- Judul: Top 5 Pembuat Custom Quest Terbanyak (Desember 2026)
-- Pertanyaan: Siapa 5 user yang paling aktif membuat quest custom
-- sendiri selama Desember 2026, sehingga bisa dianggap paling terlibat
-- dengan aplikasi? (jika jumlahnya sama, urutkan berdasarkan username)
SELECT p.id, p.username, COUNT(q.id) AS total_custom_quest
FROM public.profiles p
JOIN public.quests q ON q.user_id = p.id
WHERE q.is_daily = FALSE
  AND q.created_at >= '2026-12-01 00:00:00+07'
  AND q.created_at <  '2027-01-01 00:00:00+07'
GROUP BY p.id, p.username
ORDER BY total_custom_quest DESC, p.username ASC
LIMIT 5;