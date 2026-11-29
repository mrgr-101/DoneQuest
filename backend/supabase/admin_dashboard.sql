-- BAGIAN 1: OVERVIEW (ALIF)

-- Judul: Ringkasan Pengguna Terdaftar & Rata-Rata XP Global
-- Pertanyaan: Berapa total pengguna aktif yang terdaftar di DoneQuest saat ini dan bagaimana rata-rata XP serta level mereka?
SELECT 
  COUNT(id) AS total_pengguna,
  ROUND(AVG(xp), 2) AS rata_rata_xp,
  ROUND(AVG(level), 1) AS rata_rata_level,
  MAX(streak) AS streak_tertinggi
FROM public.profiles;

-- Judul: Performa Penyelesaian Quest Periode Desember 2026
-- Pertanyaan: Berapa jumlah quest yang dibuat pada bulan Desember 2026 dan berapa persentase tingkat keberhasilannya?
SELECT 
  COUNT(id) AS total_quest_desember,
  COUNT(CASE WHEN status = 'completed' OR is_completed = TRUE THEN 1 END) AS quest_selesai,
  ROUND(
    (COUNT(CASE WHEN status = 'completed' OR is_completed = TRUE THEN 1 END)::NUMERIC / NULLIF(COUNT(id), 0)) * 100, 
    2
  ) AS persentase_sukses
FROM public.quests
WHERE created_at >= '2026-12-01 00:00:00+07' 
  AND created_at < '2027-01-01 00:00:00+07';

-- Judul: Total Jaringan Pertemanan Aktif
-- Pertanyaan: Berapa jumlah koneksi pertemanan yang telah disetujui (accepted) dibandingkan yang masih menunggu (pending)?
SELECT 
  COUNT(CASE WHEN status = 'accepted' THEN 1 END) AS total_pertemanan_aktif,
  COUNT(CASE WHEN status = 'pending' THEN 1 END) AS permintaan_tertunda,
  COUNT(id) AS total_interaksi_pertemanan
FROM public.friendships;

-- BAGIAN 2: PERFORMANCE (RIKO)

-- Judul: Top 5 User Berdasarkan XP dan Streak
-- Pertanyaan: Siapa 5 user dengan pencapaian tertinggi yang layak masuk leaderboard? (jika XP sama, prioritaskan streak lebih panjang)
SELECT id, username, xp, level, streak
FROM public.profiles
ORDER BY xp DESC, streak DESC
LIMIT 5;

-- Judul: Top 5 Pembuat Custom Quest Terbanyak (Desember 2026)
-- Pertanyaan: Siapa 5 user yang paling aktif membuat quest custom sendiri selama Desember 2026? (jika sama, urutkan berdasarkan username)
SELECT p.id, p.username, COUNT(q.id) AS total_custom_quest
FROM public.profiles p
JOIN public.quests q ON q.user_id = p.id
WHERE q.is_daily = FALSE
  AND q.created_at >= '2026-12-01 00:00:00+07'
  AND q.created_at <  '2027-01-01 00:00:00+07'
GROUP BY p.id, p.username
ORDER BY total_custom_quest DESC, p.username ASC
LIMIT 5;

-- BAGIAN 3: TREND (DAFFA)

-- BAGIAN 4: CATEGORY (ANGGOTA 3)

-- BAGIAN 5: STATUS OPERASIONAL (RANDA)