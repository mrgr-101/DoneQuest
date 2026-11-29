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
ON CONFLICT (username) DO NOTHING;

INSERT INTO public.quests (user_id, title, description, category, difficulty, xp_reward, is_daily, is_completed, completed_at, created_at) VALUES
  ('11111111-1111-1111-1111-111111111101', 'Setup Arsitektur Database PostgreSQL', 'Membuat schema.sql dan relasi tabel DoneQuest', 'Produktivitas', 'Hard', 100, FALSE, TRUE, '2026-11-28 20:00:00+07', '2026-11-28 18:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Belajar Konsep Indexing SQL', 'Membaca dokumentasi B-Tree dan Hash Index', 'Belajar', 'Medium', 50, TRUE, TRUE, '2026-11-27 19:30:00+07', '2026-11-27 08:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Jogging Sore 30 Menit', 'Lari ringan keliling lapangan kampus USU', 'Kesehatan', 'Easy', 20, TRUE, FALSE, NULL, '2026-11-28 07:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Implementasi Routing & Navbar React', 'Menyambungkan seluruh halaman menggunakan React Router', 'Produktivitas', 'Medium', 50, FALSE, TRUE, '2026-11-28 21:00:00+07', '2026-11-28 15:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Desain Form Tambah Quest', 'Membuat komponen input quest dengan validasi difficulty', 'Produktivitas', 'Medium', 50, FALSE, FALSE, NULL, '2026-11-28 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'Query Ranking Leaderboard', 'Mengurutkan profil berdasarkan XP tertinggi', 'Belajar', 'Easy', 20, TRUE, TRUE, '2026-11-26 14:00:00+07', '2026-11-26 09:00:00+07'),
  ('11111111-1111-1111-1111-111111111105', 'Testing Endpoint Quests di Postman', 'Uji GET dan POST data quest ke Supabase REST API', 'Belajar', 'Medium', 50, FALSE, TRUE, '2026-11-28 19:00:00+07', '2026-11-28 12:00:00+07');

INSERT INTO public.friendships (user_id, friend_id, status) VALUES
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111102', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111103', 'accepted'),
  ('11111111-1111-1111-1111-111111111101', '11111111-1111-1111-1111-111111111104', 'accepted'),
  ('11111111-1111-1111-1111-111111111105', '11111111-1111-1111-1111-111111111101', 'pending')
ON CONFLICT DO NOTHING;




-- DATA DUMMY RIKO (DESEMBER 2026)
-- Bagian: Query Performance (Top 5 XP & Streak, Top 5 Custom Quest)
INSERT INTO public.quests (user_id, title, description, category, difficulty, xp_reward, is_daily, is_completed, completed_at, created_at) VALUES
  ('11111111-1111-1111-1111-111111111101', 'Review Pull Request Fitur Leaderboard', 'Memeriksa kode teman sebelum merge ke main', 'Produktivitas', 'Medium', 50, FALSE, TRUE, '2026-12-02 20:30:00+07', '2026-12-02 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Belajar Window Function SQL', 'Mempelajari RANK dan DENSE_RANK untuk peringkat', 'Belajar', 'Hard', 100, FALSE, TRUE, '2026-12-05 21:00:00+07', '2026-12-04 19:00:00+07'),
  ('11111111-1111-1111-1111-111111111101', 'Rapikan Tempat Tidur', 'Merapikan selimut dan bantal setelah bangun tidur', 'Produktivitas', 'Easy', 20, TRUE, TRUE, '2026-12-08 06:45:00+07', '2026-12-08 05:30:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Konfigurasi Environment Variable Vite', 'Menyiapkan file .env untuk koneksi Supabase', 'Produktivitas', 'Easy', 20, FALSE, TRUE, '2026-12-01 14:00:00+07', '2026-12-01 10:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Menyusun Laporan Basis Data', 'Merapikan ERD dan penjelasan relasi tabel', 'Belajar', 'Medium', 50, FALSE, TRUE, '2026-12-10 22:00:00+07', '2026-12-09 15:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Latihan Normalisasi 3NF', 'Mengerjakan soal normalisasi sampai 3NF', 'Belajar', 'Medium', 50, FALSE, FALSE, NULL, '2026-12-12 09:00:00+07'),
  ('11111111-1111-1111-1111-111111111102', 'Cuci Piring Setelah Makan', 'Mencuci dan menata piring kotor', 'Produktivitas', 'Easy', 20, TRUE, TRUE, '2026-12-15 21:30:00+07', '2026-12-15 07:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Pasang Tailwind pada Halaman Quest', 'Mengubah quest.css menjadi class Tailwind', 'Produktivitas', 'Medium', 50, FALSE, TRUE, '2026-12-03 18:00:00+07', '2026-12-03 13:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Uji Responsif di Layar Ponsel', 'Memeriksa tampilan Dashboard di ukuran mobile', 'Produktivitas', 'Easy', 20, FALSE, TRUE, '2026-12-11 17:30:00+07', '2026-12-11 15:00:00+07'),
  ('11111111-1111-1111-1111-111111111103', 'Baca Dokumentasi Supabase Auth', 'Memahami alur signUp dan signInWithPassword', 'Belajar', 'Medium', 50, FALSE, FALSE, NULL, '2026-12-18 10:00:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'Buat Query Top 5 XP Tertinggi', 'Menulis query ranking pengguna untuk Admin Dashboard', 'Belajar', 'Medium', 50, FALSE, TRUE, '2026-12-06 20:00:00+07', '2026-12-06 14:00:00+07'),
  ('11111111-1111-1111-1111-111111111104', 'Bersihkan Kamar Mandi', 'Menyikat lantai dan wastafel kamar mandi', 'Kesehatan', 'Easy', 20, TRUE, TRUE, '2026-12-20 18:30:00+07', '2026-12-20 08:00:00+07'),
  ('11111111-1111-1111-1111-111111111105', 'Uji Endpoint Friendships di Postman', 'Mengetes GET, POST, dan DELETE data pertemanan', 'Belajar', 'Medium', 50, FALSE, TRUE, '2026-12-14 19:15:00+07', '2026-12-14 16:00:00+07'),
  ('11111111-1111-1111-1111-111111111106', 'Siapkan Slide Presentasi UAS', 'Menyusun ringkasan fitur DoneQuest untuk demo', 'Produktivitas', 'Hard', 100, FALSE, FALSE, NULL, '2026-12-22 11:00:00+07');
