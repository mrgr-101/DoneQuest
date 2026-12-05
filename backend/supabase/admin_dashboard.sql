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

-- Judul: Tren Pembuatan dan Penyelesaian Quest (Oktober–Desember 2026)
-- Pertanyaan: Berapa quest yang dibuat dan diselesaikan pada setiap bulan?
WITH months AS (
  SELECT generate_series(
    DATE '2026-10-01',
    DATE '2026-12-01',
    INTERVAL '1 month'
  )::DATE AS bulan
),
created_quests AS (
  SELECT
    DATE_TRUNC('month', created_at AT TIME ZONE 'Asia/Jakarta')::DATE AS bulan,
    COUNT(id) AS quest_dibuat
  FROM public.quests
  WHERE created_at >= TIMESTAMPTZ '2026-10-01 00:00:00+07'
    AND created_at < TIMESTAMPTZ '2027-01-01 00:00:00+07'
  GROUP BY 1
),
completed_quests AS (
  SELECT
    DATE_TRUNC('month', COALESCE(completed_at, created_at) AT TIME ZONE 'Asia/Jakarta')::DATE AS bulan,
    COUNT(id) AS quest_diselesaikan
  FROM public.quests
  WHERE (status = 'completed' OR is_completed = TRUE)
    AND COALESCE(completed_at, created_at) >= TIMESTAMPTZ '2026-10-01 00:00:00+07'
    AND COALESCE(completed_at, created_at) < TIMESTAMPTZ '2027-01-01 00:00:00+07'
  GROUP BY 1
)
SELECT
  TO_CHAR(months.bulan, 'YYYY-MM') AS periode,
  COALESCE(created_quests.quest_dibuat, 0) AS quest_dibuat,
  COALESCE(completed_quests.quest_diselesaikan, 0) AS quest_diselesaikan
FROM months
LEFT JOIN created_quests USING (bulan)
LEFT JOIN completed_quests USING (bulan)
ORDER BY months.bulan;

-- Judul: Tren Pertumbuhan Pengguna Baru (Oktober–Desember 2026)
-- Pertanyaan: Berapa pengguna baru yang mendaftar setiap bulan dan berapa total pengguna kumulatif?
WITH months AS (
  SELECT generate_series(
    DATE '2026-10-01',
    DATE '2026-12-01',
    INTERVAL '1 month'
  )::DATE AS bulan
),
monthly_users AS (
  SELECT
    DATE_TRUNC('month', created_at AT TIME ZONE 'Asia/Jakarta')::DATE AS bulan,
    COUNT(id) AS pengguna_baru
  FROM public.profiles
  WHERE created_at >= TIMESTAMPTZ '2026-10-01 00:00:00+07'
    AND created_at < TIMESTAMPTZ '2027-01-01 00:00:00+07'
  GROUP BY 1
)
SELECT
  TO_CHAR(months.bulan, 'YYYY-MM') AS periode,
  COALESCE(monthly_users.pengguna_baru, 0) AS pengguna_baru,
  SUM(COALESCE(monthly_users.pengguna_baru, 0)) OVER (ORDER BY months.bulan) AS total_kumulatif
FROM months
LEFT JOIN monthly_users USING (bulan)
ORDER BY months.bulan;

-- BAGIAN 4: CATEGORY (Raffi)
-- Judul: Popularitas dan tingkat penyelesaian per kategori
-- Pertanyaan: kategori apa yang paling sering dibuat user dan kategori mana yang paling sering diselesaikan?
SELECT
    category,
    COUNT(*) AS total_quest,
    COUNT(*) FILTER (
        WHERE status = 'completed' OR is_completed = TRUE
    ) AS quest_selesai,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE status = 'completed' OR is_completed = TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS completion_rate
FROM public.quests
WHERE created_at >= '2026-11-01'
  AND created_at < '2026-12-01'
GROUP BY category
ORDER BY total_quest DESC;

-- Judul: Perbandingan Daily vs Custom Quest
-- Pertanyaan: Perbandingan dua jenis quest: - Daily Quest (is_daily = TRUE) - Custom Quest (is_daily = FALSE)?
SELECT
    CASE
        WHEN is_daily = TRUE THEN 'Harian'
        ELSE 'Custom'
    END AS tipe_quest,

    COUNT(*) AS total_quest,

    COUNT(*) FILTER (
        WHERE status = 'completed' OR is_completed = TRUE
    ) AS quest_selesai,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE status = 'completed' OR is_completed = TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS completion_rate,

    COALESCE(
        SUM(xp_reward) FILTER (
            WHERE status = 'completed' OR is_completed = TRUE
        ),
        0
    ) AS total_xp_diperoleh

FROM public.quests
WHERE created_at >= '2026-11-01'
  AND created_at < '2026-12-01'
GROUP BY is_daily
ORDER BY total_quest DESC;

-- BAGIAN 5: STATUS OPERASIONAL (RANDA)
-- Judul: Distribusi Status Quest Operasional
-- Pertanyaan: Bagaimana sebaran jumlah quest berdasarkan 3 status (pending, in_progress, completed) dan persentasenya?
SELECT
  status,
  COUNT(id) AS jumlah_quest,
  ROUND(
    (COUNT(id)::NUMERIC / NULLIF(SUM(COUNT(id)) OVER (), 0)) * 100,
    2
  ) AS persentase_status
FROM public.quests
GROUP BY status
ORDER BY jumlah_quest DESC;

-- Judul: Deteksi Quest Macet (In Progress > 3 Hari)
-- Pertanyaan: Quest mana saja yang masih berstatus 'in_progress' lebih dari 3 hari beserta durasi berjalannya?
SELECT
  q.id AS quest_id,
  q.user_id,
  p.username,
  q.title,
  q.category,
  q.created_at,
  ROUND(
    EXTRACT(EPOCH FROM ((NOW() AT TIME ZONE 'Asia/Jakarta') - (q.created_at AT TIME ZONE 'Asia/Jakarta'))) / 86400,
    1
  ) AS hari_berjalan
FROM public.quests q
LEFT JOIN public.profiles p ON p.id = q.user_id
WHERE q.status = 'in_progress'
  AND (q.created_at AT TIME ZONE 'Asia/Jakarta') < ((NOW() AT TIME ZONE 'Asia/Jakarta') - INTERVAL '3 days')
ORDER BY q.created_at ASC;