CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Akun Auth Dummy (Password: DoneQuest123!)
INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password, 
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
VALUES
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111101', 'authenticated', 'authenticated', 'alif@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"alif_rafi"}', '2026-10-01 08:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111102', 'authenticated', 'authenticated', 'frederico@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"frederico_ms"}', '2026-10-02 09:15:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111103', 'authenticated', 'authenticated', 'daffa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"user 123"}', '2026-10-03 10:30:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111104', 'authenticated', 'authenticated', 'randa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"randa_sembiring"}', '2026-10-05 11:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111105', 'authenticated', 'authenticated', 'raffi@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"raffi_ghifari"}', '2026-10-06 14:20:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111106', 'authenticated', 'authenticated', 'nadia@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"nadia_putri"}', '2026-10-10 08:45:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111107', 'authenticated', 'authenticated', 'kevin@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"kevin_tan"}', '2026-10-15 16:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111108', 'authenticated', 'authenticated', 'siti@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"siti_arahmah"}', '2026-10-20 13:10:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111109', 'authenticated', 'authenticated', 'budi@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"budi_santoso"}', '2026-11-01 09:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111110', 'authenticated', 'authenticated', 'clarissa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"clarissa_lim"}', '2026-11-12 17:30:00+07', NOW())
ON CONFLICT (id) DO NOTHING;

UPDATE auth.users
SET raw_user_meta_data = COALESCE(raw_user_meta_data, '{}'::JSONB) || '{"username":"user 123"}'::JSONB
WHERE id = '11111111-1111-1111-1111-111111111103';

-- Master Data Profiles
INSERT INTO public.profiles (id, username, email, xp, level, streak, last_active_date, created_at) VALUES
  ('11111111-1111-1111-1111-111111111101', 'alif_rafi', 'alif@donequest.id', 1450, 15, 0, NULL, '2026-10-01 08:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'frederico_ms', 'frederico@donequest.id', 1280, 13, 0, NULL, '2026-10-02 09:15:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'user 123', 'daffa@donequest.id', 1120, 12, 0, NULL, '2026-10-03 10:30:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'randa_sembiring', 'randa@donequest.id', 980, 10, 0, NULL, '2026-10-05 11:00:00+07'),
  ('11111111-1111-1111-1111-111111111105', 'raffi_ghifari', 'raffi@donequest.id', 890, 9, 0, NULL, '2026-10-06 14:20:00+07'),
  ('11111111-1111-1111-1111-111111111106', 'nadia_putri', 'nadia@donequest.id', 760, 8, 0, NULL, '2026-10-10 08:45:00+07'),
  ('11111111-1111-1111-1111-111111111107', 'kevin_tan', 'kevin@donequest.id', 640, 7, 0, NULL, '2026-10-15 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111108', 'siti_arahmah', 'siti@donequest.id', 510, 6, 0, NULL, '2026-10-20 13:10:00+07'),
  ('11111111-1111-1111-1111-111111111109', 'budi_santoso', 'budi@donequest.id', 320, 4, 0, NULL, '2026-11-01 09:00:00+07'),
  ('11111111-1111-1111-1111-111111111110', 'clarissa_lim', 'clarissa@donequest.id', 150, 2, 0, NULL, '2026-11-12 17:30:00+07')
ON CONFLICT (id) DO UPDATE SET
  username = EXCLUDED.username,
  xp = EXCLUDED.xp,
  level = EXCLUDED.level,
  streak = 0,
  last_active_date = NULL,
  created_at = EXCLUDED.created_at;

INSERT INTO public.friendships (user_id, friend_id, status) VALUES
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111102', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111103', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111104', 'accepted'),
  ('11111111-1111-1111-1111-111111111105', '11111111-1111-1111-1111-111111111101', 'pending')
ON CONFLICT (user_id, friend_id) DO NOTHING;

-- Data Dummy Riko & Quest Aktif Hari Ini (Desember 2026)
INSERT INTO public.quests (
  id, user_id, title, description, category, difficulty, xp_reward,
  is_daily, status, is_completed, created_at, completed_at
) VALUES
  ('11111111-2222-1111-1111-111111111001', '11111111-1111-1111-1111-111111111101', 'Rapikan Tempat Tidur', 'Merapikan selimut dan bantal segera setelah bangun pagi', 'Productivity', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-01 06:00:00+07', '2026-12-01 06:30:00+07'),
  ('11111111-2222-1111-1111-111111111002', '11111111-1111-1111-1111-111111111101', 'Membaca Buku Non-Fiksi 20 Halaman', 'Membaca buku pengembangan diri sebelum tidur malam', 'Reading', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-03 19:00:00+07', '2026-12-03 21:45:00+07'),
  ('11111111-2222-1111-1111-111111111003', '11111111-1111-1111-1111-111111111101', 'Jogging Sore 30 Menit', 'Lari ringan keliling lapangan kampus USU', 'Fitness', 'Medium', 50, FALSE, 'in_progress', FALSE, '2026-12-05 16:30:00+07', NULL),
  ('11111111-2222-1111-1111-111111111015', '11111111-1111-1111-1111-111111111101', 'Finalisasi Deploy Vercel & Dokumentasi', 'Mengecek integrasi Supabase dan deployment tim DoneQuest', 'Learning', 'Hard', 80, FALSE, 'pending', FALSE, '2026-12-05 17:00:00+07', NULL),
  ('11111111-2222-1111-1111-111111111004', '11111111-1111-1111-1111-111111111102', 'Cuci Piring Setelah Makan', 'Mencuci dan menata peralatan makan agar dapur bersih', 'Productivity', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-02 12:30:00+07', '2026-12-02 13:15:00+07'),
  ('11111111-2222-1111-1111-111111111005', '11111111-1111-1111-1111-111111111102', 'Latihan Listening Bahasa Inggris', 'Mendengarkan podcast bahasa Inggris selama 25 menit', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-05 18:00:00+07', '2026-12-05 18:35:00+07'),
  ('11111111-2222-1111-1111-111111111006', '11111111-1111-1111-1111-111111111102', 'Minum Air Putih 2 Liter', 'Memenuhi target hidrasi tubuh harian', 'Health', 'Easy', 20, TRUE, 'in_progress', FALSE, '2026-12-05 08:00:00+07', NULL),
  ('11111111-2222-1111-1111-111111111007', '11111111-1111-1111-1111-111111111102', 'Review Catatan Kuliah Minggu Ini', 'Merangkum materi perkuliahan ke dalam poin penting', 'Learning', 'Hard', 100, FALSE, 'pending', FALSE, '2026-12-05 16:00:00+07', NULL),
  ('11111111-2222-1111-1111-111111111008', '11111111-1111-1111-1111-111111111103', 'Menyapu dan Mengepel Kamar', 'Membersihkan lantai kamar kos di akhir pekan', 'Productivity', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-04 09:00:00+07', '2026-12-04 10:30:00+07'),
  ('11111111-2222-1111-1111-111111111009', '11111111-1111-1111-1111-111111111103', 'Tidur Sebelum Jam 11 Malam', 'Menjaga pola tidur teratur 7-8 jam sehari', 'Health', 'Medium', 50, TRUE, 'completed', TRUE, '2026-12-04 21:00:00+07', '2026-12-04 22:50:00+07'),
  ('11111111-2222-1111-1111-111111111010', '11111111-1111-1111-1111-111111111103', 'Menulis Jurnal Harian 10 Menit', 'Evaluasi target yang tercapai dan rencana besok pagi', 'Mindset', 'Easy', 20, TRUE, 'pending', FALSE, '2026-12-05 18:00:00+07', NULL),
  ('11111111-2222-1111-1111-111111111011', '11111111-1111-1111-1111-111111111104', 'Bersihkan Kamar Mandi', 'Menyikat lantai dan wastafel kamar mandi', 'Health', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-04 09:30:00+07', '2026-12-04 11:00:00+07'),
  ('11111111-2222-1111-1111-111111111012', '11111111-1111-1111-1111-111111111104', 'Hafalan 15 Kosakata Baru', 'Menghafal dan membuat kalimat dari kosakata baru', 'Learning', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-05 17:00:00+07', '2026-12-05 18:10:00+07'),
  ('11111111-2222-1111-1111-111111111013', '11111111-1111-1111-1111-111111111105', 'Push Up & Plank 15 Menit', 'Latihan kekuatan otot ringan di rumah', 'Fitness', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-05 06:45:00+07', '2026-12-05 07:15:00+07'),
  ('11111111-2222-1111-1111-111111111014', '11111111-1111-1111-1111-111111111106', 'Detox Media Sosial 2 Jam', 'Fokus belajar tanpa membuka media sosial', 'Mindset', 'Hard', 100, FALSE, 'pending', FALSE, '2026-12-05 14:00:00+07', NULL)
ON CONFLICT (id) DO NOTHING;

-- Data Dummy Daffa (Oktober 2026)
INSERT INTO public.quests (
  id, user_id, title, description, category, difficulty, xp_reward,
  is_daily, status, is_completed, created_at, completed_at
) VALUES
  ('21111111-1111-1111-1111-111111111001', '11111111-1111-1111-1111-111111111103', 'Baca Materi Pemrograman Web', 'Membaca satu bab materi React dan membuat catatan.', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-03 18:00:00+07', '2026-10-03 20:30:00+07'),
  ('21111111-1111-1111-1111-111111111002', '11111111-1111-1111-1111-111111111103', 'Olahraga Pagi', 'Jogging ringan selama 20 menit.', 'Fitness', 'Easy', 20, TRUE, 'completed', TRUE, '2026-10-04 06:30:00+07', '2026-10-04 07:10:00+07'),
  ('21111111-1111-1111-1111-111111111003', '11111111-1111-1111-1111-111111111104', 'Rapikan Meja Belajar', 'Merapikan meja dan menyusun buku kuliah.', 'Productivity', 'Easy', 20, FALSE, 'pending', FALSE, '2026-10-05 09:00:00+07', NULL),
  ('21111111-1111-1111-1111-111111111004', '11111111-1111-1111-1111-111111111105', 'Latihan SQL Dasar', 'Menyelesaikan latihan query SELECT dan JOIN.', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-06 19:00:00+07', '2026-10-06 21:00:00+07'),
  ('21111111-1111-1111-1111-111111111005', '11111111-1111-1111-1111-111111111103', 'Minum Air yang Cukup', 'Memenuhi target minum air putih hari ini.', 'Health', 'Easy', 20, TRUE, 'completed', TRUE, '2026-10-08 08:00:00+07', '2026-10-08 21:00:00+07'),
  ('21111111-1111-1111-1111-111111111006', '11111111-1111-1111-1111-111111111102', 'Belajar Bahasa Inggris', 'Berlatih listening menggunakan podcast selama 30 menit.', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-09 18:30:00+07', '2026-10-09 20:15:00+07'),
  ('21111111-1111-1111-1111-111111111007', '11111111-1111-1111-1111-111111111108', 'Persiapan Presentasi', 'Menyusun poin utama untuk presentasi kelompok.', 'Learning', 'Hard', 100, FALSE, 'pending', FALSE, '2026-10-11 13:00:00+07', NULL),
  ('21111111-1111-1111-1111-111111111008', '11111111-1111-1111-1111-111111111103', 'Selesaikan Komponen Dashboard', 'Mengerjakan komponen ringkasan statistik.', 'Productivity', 'Hard', 100, FALSE, 'in_progress', FALSE, '2026-10-12 10:00:00+07', NULL),
  ('21111111-1111-1111-1111-111111111009', '11111111-1111-1111-1111-111111111101', 'Baca Buku 15 Halaman', 'Membaca buku sebelum tidur malam.', 'Reading', 'Easy', 20, FALSE, 'completed', TRUE, '2026-10-14 20:00:00+07', '2026-10-14 21:30:00+07'),
  ('21111111-1111-1111-1111-111111111010', '11111111-1111-1111-1111-111111111103', 'Review Catatan Kuliah', 'Mengulang materi kuliah dan merapikan catatan.', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-16 18:00:00+07', '2026-10-16 19:45:00+07'),
  ('21111111-1111-1111-1111-111111111011', '11111111-1111-1111-1111-111111111106', 'Jalan Kaki Sore', 'Berjalan santai di sekitar rumah selama 25 menit.', 'Fitness', 'Easy', 20, TRUE, 'completed', TRUE, '2026-10-18 16:45:00+07', '2026-10-18 17:30:00+07'),
  ('21111111-1111-1111-1111-111111111012', '11111111-1111-1111-1111-111111111103', 'Belajar Query PostgreSQL', 'Mempelajari agregasi dan fungsi tanggal PostgreSQL.', 'Learning', 'Medium', 50, FALSE, 'pending', FALSE, '2026-10-22 15:00:00+07', NULL),
  ('21111111-1111-1111-1111-111111111013', '11111111-1111-1111-1111-111111111107', 'Bersihkan Kamar', 'Menyapu dan merapikan kamar pada akhir pekan.', 'Productivity', 'Easy', 20, FALSE, 'completed', TRUE, '2026-10-25 09:30:00+07', '2026-10-25 11:00:00+07'),
  ('21111111-1111-1111-1111-111111111014', '11111111-1111-1111-1111-111111111103', 'Rencanakan Target Mingguan', 'Menyusun target belajar dan kebiasaan untuk minggu depan.', 'Productivity', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-29 18:30:00+07', '2026-10-29 20:00:00+07')
ON CONFLICT (id) DO NOTHING;

-- Data Dummy Raffi (November 2026)
INSERT INTO public.quests (
  id, user_id, title, description, category, difficulty, xp_reward,
  is_daily, status, is_completed, created_at, completed_at
) VALUES
INSERT INTO public.quests (
  id, user_id, title, description, category, difficulty, xp_reward,
  is_daily, status, is_completed, created_at, completed_at
) VALUES
  ('41111111-1111-1111-1111-111111111001', '11111111-1111-1111-1111-111111111105', 'Morning Workout', 'Olahraga pagi 15 menit', 'Fitness', 'Easy', 20, TRUE, 'completed', TRUE, '2026-11-01 07:00:00+07', '2026-11-01 07:30:00+07'),
  ('41111111-1111-1111-1111-111111111002', '11111111-1111-1111-1111-111111111105', 'Read 10 Pages', 'Membaca buku 10 halaman', 'Reading', 'Easy', 15, TRUE, 'completed', TRUE, '2026-11-02 08:00:00+07', '2026-11-02 09:00:00+07'),
  ('41111111-1111-1111-1111-111111111003', '11111111-1111-1111-1111-111111111105', 'Finish Daily Tasks', 'Menyelesaikan tiga tugas prioritas hari ini',  'Productivity', 'Medium', 30, FALSE, 'completed', TRUE,  '2026-11-03 09:00:00+07', '2026-11-03 11:00:00+07'),
  ('41111111-1111-1111-1111-111111111004', '11111111-1111-1111-1111-111111111105', 'Meditasi 10 Menit', 'Meditasi pagi untuk menenangkan pikiran', 'Mindfulness',  'Easy',   10, TRUE,  'completed', TRUE,  '2026-11-05 06:30:00+07', '2026-11-05 06:45:00+07'),
  ('41111111-1111-1111-1111-111111111005', '11111111-1111-1111-1111-111111111105', 'Minum Air 2 Liter', 'Memenuhi target hidrasi harian', 'Health', 'Easy', 10, TRUE,  'completed', TRUE,  '2026-11-07 20:00:00+07', '2026-11-07 21:00:00+07'),
  ('41111111-1111-1111-1111-111111111006', '11111111-1111-1111-1111-111111111105', 'Belajar Coding 1 Jam', 'Latihan React hooks dan state management', 'Learning', 'Medium', 25, FALSE, 'completed', TRUE,  '2026-11-09 19:00:00+07', '2026-11-09 20:15:00+07'),
  ('41111111-1111-1111-1111-111111111007', '11111111-1111-1111-1111-111111111105', 'Review Budget Bulanan', 'Cek pengeluaran dan sisa budget November', 'Finance', 'Medium', 20, FALSE, 'pending', FALSE, '2026-11-11 10:00:00+07', NULL),
  ('41111111-1111-1111-1111-111111111008', '11111111-1111-1111-1111-111111111105', 'Jalan Santai Sore', 'Jalan santai 20 menit keliling komplek', 'Fitness', 'Easy', 15, TRUE,  'completed', TRUE,  '2026-11-13 17:00:00+07', '2026-11-13 17:25:00+07'),
  ('41111111-1111-1111-1111-111111111009', '11111111-1111-1111-1111-111111111105', 'Menulis Jurnal Harian', 'Refleksi pencapaian hari ini',  'Mindfulness',  'Easy', 10, TRUE,  'completed', TRUE,  '2026-11-15 21:00:00+07', '2026-11-15 21:20:00+07'),
  ('41111111-1111-1111-1111-111111111010', '11111111-1111-1111-1111-111111111105', 'Deep Work 90 Menit', 'Fokus kerja tanpa distraksi', 'Productivity', 'Hard', 50, FALSE, 'in_progress', FALSE, '2026-11-18 09:00:00+07', NULL),
  ('41111111-1111-1111-1111-111111111011', '11111111-1111-1111-1111-111111111105', 'Latihan Speaking Inggris','Latihan speaking 15 menit via app', 'Learning', 'Medium', 20, TRUE,  'completed', TRUE,  '2026-11-20 08:00:00+07', '2026-11-20 08:20:00+07'),
  ('41111111-1111-1111-1111-111111111012', '11111111-1111-1111-1111-111111111105', 'Stretching Sebelum Tidur','Peregangan ringan 5 menit', 'Health', 'Easy', 10, TRUE, 'pending', FALSE, '2026-11-22 22:00:00+07', NULL),
  ('41111111-1111-1111-1111-111111111013', '11111111-1111-1111-1111-111111111105', 'Baca 20 Halaman', 'Membaca buku non-fiksi 20 halaman', 'Reading', 'Medium', 25, FALSE, 'completed', TRUE, '2026-11-25 20:00:00+07', '2026-11-25 21:10:00+07'),
  ('41111111-1111-1111-1111-111111111014', '11111111-1111-1111-1111-111111111105', 'Rencana Desember','Menyusun rencana dan target Desember', 'Productivity', 'Medium', 30, FALSE, 'completed', TRUE, '2026-11-28 19:00:00+07', '2026-11-28 20:00:00+07'),
  ('41111111-1111-1111-1111-111111111015', '11111111-1111-1111-1111-111111111105', 'Refleksi Akhir Bulan', 'Refleksi pencapaian selama November', 'Mindfulness',  'Hard',   40, FALSE, 'completed', TRUE, '2026-11-30 20:00:00+07', '2026-11-30 21:00:00+07')
ON CONFLICT (id) DO NOTHING;

-- Data Dummy Randa (Lintas Okt-Des 2026 & Friendships)
INSERT INTO public.quests (
  id, user_id, title, description, category, difficulty, xp_reward,
  is_daily, status, is_completed, created_at, completed_at
) VALUES
  ('31111111-1111-1111-1111-111111111001', '11111111-1111-1111-1111-111111111104', 'Setup Lingkungan Kerja Awal', 'Menyiapkan editor dan folder proyek di laptop', 'Productivity', 'Easy', 20, FALSE, 'completed', TRUE, '2026-10-07 09:00:00+07', '2026-10-07 10:30:00+07'),
  ('31111111-1111-1111-1111-111111111002', '11111111-1111-1111-1111-111111111104', 'Membaca Dokumentasi Relasi Tabel', 'Mempelajari relasi antar tabel di skema basis data', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-10-12 14:00:00+07', '2026-10-12 16:00:00+07'),
  ('31111111-1111-1111-1111-111111111003', '11111111-1111-1111-1111-111111111106', 'Peregangan Tubuh di Sela Belajar', 'Peregangan ringan selama 15 menit setelah duduk lama', 'Health', 'Easy', 20, TRUE, 'completed', TRUE, '2026-10-19 15:00:00+07', '2026-10-19 15:20:00+07'),
  ('31111111-1111-1111-1111-111111111004', '11111111-1111-1111-1111-111111111107', 'Cek Checklist Tugas Mingguan', 'Menyusun daftar prioritas tugas akhir bulan', 'Productivity', 'Easy', 20, FALSE, 'pending', FALSE, '2026-10-27 11:00:00+07', NULL),
  ('31111111-1111-1111-1111-111111111005', '11111111-1111-1111-1111-111111111104', 'Uji Coba Endpoint GET & POST', 'Menguji respons endpoint dasar pada lingkungan pengujian', 'Learning', 'Medium', 50, FALSE, 'completed', TRUE, '2026-11-04 10:00:00+07', '2026-11-04 12:15:00+07'),
  ('31111111-1111-1111-1111-111111111006', '11111111-1111-1111-1111-111111111104', 'Audit Aturan Akses Tabel', 'Meninjau kebutuhan pembatasan akses data pengguna', 'Learning', 'Hard', 100, FALSE, 'in_progress', FALSE, '2026-11-10 09:00:00+07', NULL),
  ('31111111-1111-1111-1111-111111111007', '11111111-1111-1111-1111-111111111108', 'Jalan Santai Pagi 20 Menit', 'Berjalan kaki santai di sekitar area rumah', 'Fitness', 'Easy', 20, TRUE, 'completed', TRUE, '2026-11-15 07:00:00+07', '2026-11-15 07:25:00+07'),
  ('31111111-1111-1111-1111-111111111008', '11111111-1111-1111-1111-111111111109', 'Evaluasi Catatan Praktikum', 'Merapikan ringkasan materi praktikum minggu ini', 'Learning', 'Medium', 50, FALSE, 'pending', FALSE, '2026-11-21 16:00:00+07', NULL),
  ('31111111-1111-1111-1111-111111111009', '11111111-1111-1111-1111-111111111110', 'Tidur Cukup 7 Jam', 'Menjaga waktu istirahat malam agar tetap bugar', 'Health', 'Easy', 20, TRUE, 'completed', TRUE, '2026-11-26 22:00:00+07', '2026-11-27 06:00:00+07'),
  ('31111111-1111-1111-1111-111111111010', '11111111-1111-1111-1111-111111111104', 'Verifikasi Alur Login ke Dashboard', 'Menguji alur masuk pengguna hingga halaman utama', 'Productivity', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-01 09:30:00+07', '2026-12-01 11:00:00+07'),
  ('31111111-1111-1111-1111-111111111011', '11111111-1111-1111-1111-111111111104', 'Pengecekan Quest Berjalan Lama', 'Menelusuri quest yang belum selesai melewati batas hari', 'Productivity', 'Medium', 50, FALSE, 'in_progress', FALSE, '2026-12-01 13:00:00+07', NULL),
  ('31111111-1111-1111-1111-111111111012', '11111111-1111-1111-1111-111111111106', 'Minum Air Putih Teratur', 'Memenuhi kebutuhan cairan harian saat beraktivitas', 'Health', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-02 08:00:00+07', '2026-12-02 20:00:00+07'),
  ('31111111-1111-1111-1111-111111111013', '11111111-1111-1111-1111-111111111107', 'Latihan Soal Basis Data', 'Mengerjakan latihan query dan analisis skema', 'Learning', 'Hard', 100, FALSE, 'in_progress', FALSE, '2026-12-03 15:00:00+07', NULL),
  ('31111111-1111-1111-1111-111111111014', '11111111-1111-1111-1111-111111111109', 'Persiapan Agenda Kegiatan Kampus', 'Menyiapkan perlengkapan sebelum menghadiri acara kampus', 'Productivity', 'Easy', 20, FALSE, 'pending', FALSE, '2026-12-04 17:00:00+07', NULL)
ON CONFLICT (id) DO NOTHING;

-- Data Dummy Friendships Tambahan - Randa
INSERT INTO public.friendships (user_id, friend_id, status) VALUES
  ('11111111-1111-1111-1111-111111111104', '11111111-1111-1111-1111-111111111105', 'accepted'),
  ('11111111-1111-1111-1111-111111111104', '11111111-1111-1111-1111-111111111106', 'accepted'),
  ('11111111-1111-1111-1111-111111111107', '11111111-1111-1111-1111-111111111104', 'pending'),
  ('11111111-1111-1111-1111-111111111108', '11111111-1111-1111-1111-111111111109', 'accepted')
ON CONFLICT (user_id, friend_id) DO NOTHING;

-- Sinkronisasi Token & Identities agar semua akun dummy bisa langsung login
UPDATE auth.users
SET
  confirmation_token = COALESCE(confirmation_token, ''),
  recovery_token = COALESCE(recovery_token, ''),
  email_change_token_new = COALESCE(email_change_token_new, ''),
  email_change = COALESCE(email_change, ''),
  email_change_token_current = COALESCE(email_change_token_current, ''),
  phone_change = COALESCE(phone_change, ''),
  phone_change_token = COALESCE(phone_change_token, ''),
  reauthentication_token = COALESCE(reauthentication_token, '')
WHERE email IS NOT NULL;

INSERT INTO auth.identities (
  id,
  user_id,
  identity_data,
  provider,
  provider_id,
  last_sign_in_at,
  created_at,
  updated_at
)
SELECT
  gen_random_uuid(),
  u.id,
  jsonb_build_object(
    'sub', u.id::text,
    'email', u.email,
    'email_verified', true,
    'phone_verified', false
  ),
  'email',
  u.id::text,
  NOW(),
  NOW(),
  NOW()
FROM auth.users u
WHERE NOT EXISTS (
  SELECT 1
  FROM auth.identities i
  WHERE i.user_id = u.id AND i.provider = 'email'
);

-- Tandai Daily Quest lama sebagai riwayat berdasarkan tanggal pembuatannya.
-- Data lama tidak dihapus dan Custom Quest tetap terpisah.
UPDATE public.quests
SET daily_quest_date = (created_at AT TIME ZONE 'Asia/Jakarta')::DATE,
    quest_source = 'system_daily'
WHERE is_daily = TRUE
  AND daily_quest_date IS NULL;

-- Generate 5 Daily Quest standar yang sama untuk seluruh user pada hari ini.
-- Fungsi idempotent sehingga seed dapat dijalankan ulang tanpa duplikasi.
SELECT public.generate_daily_quests();
