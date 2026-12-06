-- ====================================================================================
-- UAS BASIS DATA
-- ====================================================================================
-- Judul Proyek : DoneQuest
-- Lab          : 5, 6
-- Anggota      :
--   1. 251401003 | Muhammad Alif Rafi (Ketua)
--   2. 251401123 | Frederico Manuel Sembiring
--   3. 251401093 | Daffa Fadhillah Reika
--   4. 251401114 | Randa Agung Sembiring
--   5. 251401042 | Muhammad Raffi Ghifari Razly
-- ====================================================================================
-- PETUNJUK
--   - Minimal 10 query: OVERVIEW minimal 3, komponen lain minimal 1.
--   - QUERY 8 sampai 10 bebas: isi komponennya sendiri sesuai kebutuhan website.
--   - Ganti semua tanda [ ... ], termasuk teks contohnya.
--   - HASIL diisi dengan output query, maksimal 10 baris pertama.
--   - Query lebih dari 10 ditulis setelah QUERY 10 (lihat bagian paling bawah).
-- ====================================================================================


-- ------------------------------------------------------------------------------------
-- [QUERY 1] OVERVIEW
-- ------------------------------------------------------------------------------------
-- JUDUL   : Ringkasan Pengguna Terdaftar & Rata-Rata XP Global
-- MASALAH : Admin ingin mengetahui total pengguna aktif yang terdaftar di DoneQuest saat ini beserta rata-rata XP, level, dan streak tertinggi mereka tanpa menghitung manual.

SELECT 
  COUNT(id) AS total_pengguna,
  ROUND(AVG(xp), 2) AS rata_rata_xp,
  ROUND(AVG(level), 1) AS rata_rata_level,
  MAX(streak) AS streak_tertinggi
FROM public.profiles;

-- HASIL   :
-- https://drive.google.com/file/d/1WVGiwKjdVjW8BTP6bCC5Zy3ytEH8Sjj3/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 2] OVERVIEW
-- ------------------------------------------------------------------------------------
-- JUDUL   : Performa Penyelesaian Quest Periode Desember 2026
-- MASALAH : Admin ingin mengukur jumlah quest yang dibuat pada bulan Desember 2026 serta persentase tingkat keberhasilan penyelesaiannya.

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

-- HASIL   :
-- https://drive.google.com/file/d/1evy2wBoW8daUc_48SqSOo9DoHYpHgJzJ/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 3] OVERVIEW
-- ------------------------------------------------------------------------------------
-- JUDUL   : Total Jaringan Pertemanan Aktif
-- MASALAH : Admin ingin memantau seberapa aktif fitur sosial dengan membandingkan koneksi pertemanan yang telah disetujui (accepted) dan yang masih tertunda (pending).

SELECT 
  COUNT(CASE WHEN status = 'accepted' THEN 1 END) AS total_pertemanan_aktif,
  COUNT(CASE WHEN status = 'pending' THEN 1 END) AS permintaan_tertunda,
  COUNT(id) AS total_interaksi_pertemanan
FROM public.friendships;

-- HASIL   :
-- https://drive.google.com/file/d/1PKvqy1-_MX6Y_mDir1kVDsTwU-y5lftX/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 4] TREND
-- ------------------------------------------------------------------------------------
-- JUDUL   : Tren Pembuatan dan Penyelesaian Quest (Oktober–Desember 2026)
-- MASALAH : Admin ingin melihat perkembangan aktivitas pengguna dari bulan ke bulan berdasarkan jumlah quest yang dibuat dan diselesaikan.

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

-- HASIL   :
-- https://drive.google.com/file/d/1flEFL6UdpVOvGr3VzdI0HW_AwPhKhfre/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 5] CATEGORY
-- ------------------------------------------------------------------------------------
-- JUDUL   : Popularitas dan Tingkat Penyelesaian per Kategori (November 2026)
-- MASALAH : Admin ingin mengetahui kategori quest apa yang paling sering dibuat pengguna dan kategori mana yang memiliki tingkat penyelesaian tertinggi.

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
WHERE created_at >= '2026-11-01 00:00:00+07'
  AND created_at < '2026-12-01 00:00:00+07'
GROUP BY category
ORDER BY total_quest DESC;

-- HASIL   :
-- https://drive.google.com/file/d/1SWBWKR4Ogsni1hUARGx2DQTQVwmSnNrl/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 6] PERFORMANCE
-- ------------------------------------------------------------------------------------
-- JUDUL   : Top 5 User Berdasarkan XP dan Streak
-- MASALAH : Admin ingin menampilkan 5 pengguna dengan pencapaian tertinggi pada papan peringkat (leaderboard), dengan memprioritaskan streak terpanjang jika XP sama.

SELECT id, username, xp, level, streak
FROM public.profiles
ORDER BY xp DESC, streak DESC
LIMIT 5;

-- HASIL   :
-- https://drive.google.com/file/d/165vAWdB7YwWihSNFaksXkNQVTz7G7r39/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 7] STATUS OPERASIONAL
-- ------------------------------------------------------------------------------------
-- JUDUL   : Deteksi Quest Macet (In Progress > 3 Hari)
-- MASALAH : Admin ingin mengidentifikasi quest mana saja yang masih berstatus 'in_progress' lebih dari 3 hari beserta durasi berjalannya untuk evaluasi kendala pengguna.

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

-- HASIL   :
-- https://drive.google.com/file/d/1FtjTEK544fEduVA_P1s7xeOYud-MCE2k/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 8] PERFORMANCE
-- ------------------------------------------------------------------------------------
-- JUDUL   : Top 5 Pembuat Custom Quest Terbanyak (Desember 2026)
-- MASALAH : Admin ingin mengetahui siapa 5 pengguna yang paling inisiatif membuat tantangan mandiri (Custom Quest) selama bulan Desember 2026.

SELECT p.id, p.username, COUNT(q.id) AS total_custom_quest
FROM public.profiles p
JOIN public.quests q ON q.user_id = p.id
WHERE q.is_daily = FALSE
  AND q.created_at >= '2026-12-01 00:00:00+07'
  AND q.created_at <  '2027-01-01 00:00:00+07'
GROUP BY p.id, p.username
ORDER BY total_custom_quest DESC, p.username ASC
LIMIT 5;

-- HASIL   :
-- https://drive.google.com/file/d/1okhpGErFUaZGTz7B3Mr-Ertg8pbNPxdT/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 9] TREND
-- ------------------------------------------------------------------------------------
-- JUDUL   : Tren Pertumbuhan Pengguna Baru (Oktober–Desember 2026)
-- MASALAH : Admin ingin memantau laju pendaftaran pengguna baru setiap bulan beserta akumulasi total pengguna terdaftar.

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

-- HASIL   :
-- https://drive.google.com/file/d/1Dpq-phWzXvKtCKqDWRBIO8_80DGqLiA3/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 10] CATEGORY
-- ------------------------------------------------------------------------------------
-- JUDUL   : Perbandingan Daily vs Custom Quest (November 2026)
-- MASALAH : Admin ingin membandingkan performa, tingkat penyelesaian, dan total distribusi XP antara Daily Quest (Harian) dan Custom Quest.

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
WHERE created_at >= '2026-11-01 00:00:00+07'
  AND created_at < '2026-12-01 00:00:00+07'
GROUP BY is_daily
ORDER BY total_quest DESC;

-- HASIL   :
-- https://drive.google.com/file/d/1flmrqEe1dRPAYETr71me0MDjPdOwEafi/view?usp=drive_link


-- ------------------------------------------------------------------------------------
-- [QUERY 11] STATUS OPERASIONAL
-- ------------------------------------------------------------------------------------
-- JUDUL   : Distribusi Status Quest Operasional
-- MASALAH : Admin ingin melihat proporsi seluruh quest yang ada di sistem berdasarkan 3 status operasional (pending, in_progress, completed).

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

-- HASIL   :
-- https://drive.google.com/file/d/1FxR8zgdaS5Ccpq8X8B1VE3Sevne-GCzr/view?usp=drive_link


-- ====================================================================================
-- AKHIR FILE
-- ====================================================================================