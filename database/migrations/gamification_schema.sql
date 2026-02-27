-- GAMIFICATION SCHEMA UPDATE

-- 1. Table: soal
CREATE TABLE IF NOT EXISTS public.soal (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    kuis_id UUID NOT NULL REFERENCES public.kuis(id) ON DELETE CASCADE,
    pertanyaan TEXT NOT NULL,
    tipe TEXT DEFAULT 'pg', -- 'pg' (Pilihan Ganda) or 'esai'
    bobot INT DEFAULT 10,
    durasi_detik INT DEFAULT 60, -- Timer per soal
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Table: jawaban (untuk PG)
CREATE TABLE IF NOT EXISTS public.jawaban (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    soal_id UUID NOT NULL REFERENCES public.soal(id) ON DELETE CASCADE,
    teks_jawaban TEXT NOT NULL,
    is_correct BOOLEAN DEFAULT FALSE
);

-- 3. Table: hasil_kuis (Header hasil pengerjaan)
CREATE TABLE IF NOT EXISTS public.hasil_kuis (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    kuis_id UUID NOT NULL REFERENCES public.kuis(id) ON DELETE CASCADE,
    mahasiswa_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    total_nilai INT DEFAULT 0,
    xp_earned INT DEFAULT 0,
    waktu_mulai TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    waktu_selesai TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Table: detail_jawaban_mahasiswa (Detail per soal)
CREATE TABLE IF NOT EXISTS public.detail_jawaban_mahasiswa (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    hasil_kuis_id UUID NOT NULL REFERENCES public.hasil_kuis(id) ON DELETE CASCADE,
    soal_id UUID NOT NULL REFERENCES public.soal(id) ON DELETE CASCADE,
    jawaban_mahasiswa TEXT, -- Bisa ID jawaban (PG) atau teks (Esai)
    is_correct BOOLEAN DEFAULT FALSE,
    poin_diperoleh INT DEFAULT 0,
    waktu_menjawab_detik INT DEFAULT 0
);

-- 5. Table: user_gamification (Stats user)
CREATE TABLE IF NOT EXISTS public.user_gamification (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    level INT DEFAULT 1,
    current_xp INT DEFAULT 0,
    total_score INT DEFAULT 0,
    streak_count INT DEFAULT 0, -- Jawaban benar berturut-turut (global atau sesi terakhir)
    badges JSONB DEFAULT '[]'::JSONB, -- Array of strings/objects
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Update kuis table if needed
ALTER TABLE public.kuis 
ADD COLUMN IF NOT EXISTS kode TEXT,
ADD COLUMN IF NOT EXISTS deskripsi TEXT,
ADD COLUMN IF NOT EXISTS durasi_total_menit INT DEFAULT 60;
