CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Akun Auth Dummy (Password: DoneQuest123!)
INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password, 
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
VALUES
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111101', 'authenticated', 'authenticated', 'alif@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"alif_rafi"}', '2026-10-01 08:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111102', 'authenticated', 'authenticated', 'frederico@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"frederico_ms"}', '2026-10-02 09:15:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111103', 'authenticated', 'authenticated', 'daffa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"daffa_reika"}', '2026-10-03 10:30:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111104', 'authenticated', 'authenticated', 'randa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"randa_sembiring"}', '2026-10-05 11:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111105', 'authenticated', 'authenticated', 'raffi@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"raffi_ghifari"}', '2026-10-06 14:20:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111106', 'authenticated', 'authenticated', 'nadia@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"nadia_putri"}', '2026-10-10 08:45:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111107', 'authenticated', 'authenticated', 'kevin@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"kevin_tan"}', '2026-10-15 16:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111108', 'authenticated', 'authenticated', 'siti@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"siti_arahmah"}', '2026-10-20 13:10:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111109', 'authenticated', 'authenticated', 'budi@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"budi_santoso"}', '2026-11-01 09:00:00+07', NOW()),
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111110', 'authenticated', 'authenticated', 'clarissa@donequest.id', crypt('DoneQuest123!', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"username":"clarissa_lim"}', '2026-11-12 17:30:00+07', NOW())
ON CONFLICT (id) DO NOTHING;

-- Master Data Profiles (Alif)
INSERT INTO public.profiles (id, username, email, xp, level, streak, created_at) VALUES
  ('11111111-1111-1111-1111-111111111101', 'alif_rafi', 'alif@donequest.id', 1450, 15, 14, '2026-10-01 08:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'frederico_ms', 'frederico@donequest.id', 1280, 13, 11, '2026-10-02 09:15:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'daffa_reika', 'daffa@donequest.id', 1120, 12, 9, '2026-10-03 10:30:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'randa_sembiring', 'randa@donequest.id', 980, 10, 7, '2026-10-05 11:00:00+07'),
  ('11111111-1111-1111-1111-111111111105', 'raffi_ghifari', 'raffi@donequest.id', 890, 9, 6, '2026-10-06 14:20:00+07'),
  ('11111111-1111-1111-1111-111111111106', 'nadia_putri', 'nadia@donequest.id', 760, 8, 5, '2026-10-10 08:45:00+07'),
  ('11111111-1111-1111-1111-111111111107', 'kevin_tan', 'kevin@donequest.id', 640, 7, 4, '2026-10-15 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111108', 'siti_arahmah', 'siti@donequest.id', 510, 6, 3, '2026-10-20 13:10:00+07'),
  ('11111111-1111-1111-1111-111111111109', 'budi_santoso', 'budi@donequest.id', 320, 4, 2, '2026-11-01 09:00:00+07'),
  ('11111111-1111-1111-1111-111111111110', 'clarissa_lim', 'clarissa@donequest.id', 150, 2, 1, '2026-11-12 17:30:00+07')
ON CONFLICT (id) DO UPDATE SET
  xp = EXCLUDED.xp,
  level = EXCLUDED.level,
  streak = EXCLUDED.streak,
  created_at = EXCLUDED.created_at;

INSERT INTO public.friendships (user_id, friend_id, status) VALUES
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111102', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111103', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111104', 'accepted'),
  ('11111111-1111-1111-1111-111111111105', '11111111-1111-1111-1111-111111111101', 'pending')
ON CONFLICT (user_id, friend_id) DO NOTHING;

-- Data Dummy Riko (Desember 2026)
INSERT INTO public.quests (user_id, title, description, category, difficulty, xp_reward, is_daily, status, is_completed, completed_at, created_at) VALUES
  ('11111111-1111-1111-1111-111111111101', 'Rapikan Tempat Tidur', 'Merapikan selimut dan bantal segera setelah bangun pagi', 'Produktivitas', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-01 06:30:00+07', '2026-12-01 06:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Membaca Buku Non-Fiksi 20 Halaman', 'Membaca buku pengembangan diri sebelum tidur malam', 'Belajar', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-03 21:45:00+07', '2026-12-03 19:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Jogging Sore 30 Menit', 'Lari ringan keliling lapangan kampus USU', 'Kesehatan', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-06 17:30:00+07', '2026-12-06 16:30:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Cuci Piring Setelah Makan', 'Mencuci dan menata peralatan makan agar dapur bersih', 'Produktivitas', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-02 13:15:00+07', '2026-12-02 12:30:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Latihan Listening Bahasa Inggris', 'Mendengarkan podcast bahasa Inggris selama 25 menit', 'Belajar', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-05 20:00:00+07', '2026-12-05 18:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Minum Air Putih 2 Liter', 'Memenuhi target hidrasi tubuh harian', 'Kesehatan', 'Easy', 20, TRUE, 'in_progress', FALSE, NULL, '2026-12-08 08:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Review Catatan Kuliah Minggu Ini', 'Merangkum materi perkuliahan ke dalam poin penting', 'Belajar', 'Hard', 100, FALSE, 'completed', TRUE, '2026-12-11 21:00:00+07', '2026-12-11 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Menyapu dan Mengepel Kamar', 'Membersihkan lantai kamar kos di akhir pekan', 'Produktivitas', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-04 10:30:00+07', '2026-12-04 09:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Tidur Sebelum Jam 11 Malam', 'Menjaga pola tidur teratur 7-8 jam sehari', 'Kesehatan', 'Medium', 50, TRUE, 'completed', TRUE, '2026-12-09 22:50:00+07', '2026-12-09 21:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Menulis Jurnal Harian 10 Menit', 'Evaluasi target yang tercapai dan rencana besok pagi', 'Produktivitas', 'Easy', 20, TRUE, 'pending', FALSE, NULL, '2026-12-13 20:00:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'Bersihkan Kamar Mandi', 'Menyikat lantai dan wastafel kamar mandi', 'Kesehatan', 'Medium', 50, FALSE, 'completed', TRUE, '2026-12-07 11:00:00+07', '2026-12-07 09:30:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'Hafalan 15 Kosakata Baru', 'Menghafal dan membuat kalimat dari kosakata baru', 'Belajar', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-14 19:30:00+07', '2026-12-14 18:00:00+07'),
  ('11111111-1111-1111-1111-111111111105', 'Push Up & Plank 15 Menit', 'Latihan kekuatan otot ringan di rumah', 'Kesehatan', 'Easy', 20, TRUE, 'completed', TRUE, '2026-12-16 07:15:00+07', '2026-12-16 06:45:00+07'),
  ('11111111-1111-1111-1111-111111111106', 'Detox Media Sosial 2 Jam', 'Fokus belajar tanpa membuka media sosial', 'Produktivitas', 'Hard', 100, FALSE, 'pending', FALSE, NULL, '2026-12-19 14:00:00+07');

-- Data Dummy Daffa (Oktober 2026)

-- Data Dummy Anggota 3 (November 2026)

-- Data Dummy Randa (Lintas Okt-Des 2026 & Friendships)