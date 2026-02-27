-- FIX SCHEMA: Run this entire script in Supabase SQL Editor

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 0. Ensure 'kuis' table exists (Dependency for soal & hasil_kuis)
CREATE TABLE IF NOT EXISTS public.kuis (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    judul TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 1. Table: soal
CREATE TABLE IF NOT EXISTS public.soal (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    kuis_id UUID NOT NULL REFERENCES public.kuis(id) ON DELETE CASCADE,
    pertanyaan TEXT NOT NULL,
    tipe TEXT DEFAULT 'pg',
    bobot INT DEFAULT 10,
    durasi_detik INT DEFAULT 60,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Table: jawaban
CREATE TABLE IF NOT EXISTS public.jawaban (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    soal_id UUID NOT NULL REFERENCES public.soal(id) ON DELETE CASCADE,
    teks_jawaban TEXT NOT NULL,
    is_correct BOOLEAN DEFAULT FALSE
);

-- 3. Table: hasil_kuis (Causes ERROR 42P01 if missing when referenced)
CREATE TABLE IF NOT EXISTS public.hasil_kuis (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    kuis_id UUID NOT NULL REFERENCES public.kuis(id) ON DELETE CASCADE,
    mahasiswa_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    total_nilai INT DEFAULT 0,
    xp_earned INT DEFAULT 0,
    waktu_mulai TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    waktu_selesai TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Table: detail_jawaban_mahasiswa
CREATE TABLE IF NOT EXISTS public.detail_jawaban_mahasiswa (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    hasil_kuis_id UUID NOT NULL REFERENCES public.hasil_kuis(id) ON DELETE CASCADE,
    soal_id UUID NOT NULL REFERENCES public.soal(id) ON DELETE CASCADE,
    jawaban_mahasiswa TEXT,
    is_correct BOOLEAN DEFAULT FALSE,
    poin_diperoleh INT DEFAULT 0,
    waktu_menjawab_detik INT DEFAULT 0
);

-- 5. Table: user_gamification
CREATE TABLE IF NOT EXISTS public.user_gamification (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    level INT DEFAULT 1,
    current_xp INT DEFAULT 0,
    total_score INT DEFAULT 0,
    streak_count INT DEFAULT 0,
    badges JSONB DEFAULT '[]'::JSONB,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Add columns to 'kuis' safely
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='kode') THEN
        ALTER TABLE public.kuis ADD COLUMN kode TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='deskripsi') THEN
        ALTER TABLE public.kuis ADD COLUMN deskripsi TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='durasi_total_menit') THEN
        ALTER TABLE public.kuis ADD COLUMN durasi_total_menit INT DEFAULT 60;
    END IF;
END $$;
