-- DROP table first to ensure we start with a clean schema (Fixes missing column error)
DROP TABLE IF EXISTS public.praktikum_submission CASCADE;

-- Re-create praktikum_submission table with ALL columns
CREATE TABLE public.praktikum_submission (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    mahasiswa_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    kelas_id UUID REFERENCES public.kelas(id) ON DELETE SET NULL,
    judul TEXT,
    modul TEXT,
    status TEXT DEFAULT 'draft', -- 'draft', 'submitted', 'graded'
    
    -- Data Pengamatan
    kotak_1 INT DEFAULT 0,
    kotak_2 INT DEFAULT 0,
    kotak_3 INT DEFAULT 0,
    kotak_4 INT DEFAULT 0,
    total_sel INT DEFAULT 0,
    
    -- Perhitungan
    faktor_pengenceran FLOAT DEFAULT 0,
    volume_kamar_hitung FLOAT DEFAULT 0,
    hasil_akhir FLOAT DEFAULT 0,
    
    -- Dokumentasi
    foto_mikroskop_url TEXT,
    screenshot_simulator_url TEXT,
    
    -- Catatan & Kesimpulan
    catatan TEXT,
    kesimpulan TEXT, -- 'Normal', 'Anemia', 'Polisitemia'
    
    -- Penilaian Dosen
    nilai FLOAT,
    feedback TEXT,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    submitted_at TIMESTAMP WITH TIME ZONE
);

-- Enable RLS
ALTER TABLE public.praktikum_submission ENABLE ROW LEVEL SECURITY;

-- Policies

-- 1. Student view own submissions
CREATE POLICY "Student view own submissions" ON public.praktikum_submission
FOR SELECT TO authenticated
USING (mahasiswa_id = auth.uid());

-- 2. Student insert their own submissions
CREATE POLICY "Student insert submissions" ON public.praktikum_submission
FOR INSERT TO authenticated
WITH CHECK (mahasiswa_id = auth.uid());

-- 3. Student can update their own submissions
CREATE POLICY "Student update submissions" ON public.praktikum_submission
FOR UPDATE TO authenticated
USING (mahasiswa_id = auth.uid());

-- 4. Dosen can view submissions for their classes
CREATE POLICY "Dosen view class submissions" ON public.praktikum_submission
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.kelas
        WHERE kelas.id = praktikum_submission.kelas_id
        AND kelas.dosen_id = auth.uid()
    )
);

-- 5. Dosen can update (grade) submissions for their classes
CREATE POLICY "Dosen grade submissions" ON public.praktikum_submission
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.kelas
        WHERE kelas.id = praktikum_submission.kelas_id
        AND kelas.dosen_id = auth.uid()
    )
);
