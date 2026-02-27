-- Create tugas_submission table if not exists
CREATE TABLE IF NOT EXISTS public.tugas_submission (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    tugas_id UUID NOT NULL REFERENCES public.tugas(id) ON DELETE CASCADE,
    mahasiswa_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    file_url TEXT,
    link_url TEXT,
    catatan TEXT,
    nilai INT,
    feedback TEXT,
    submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add columns if table exists but columns missing (idempotency)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='tugas_submission' AND column_name='file_url') THEN
        ALTER TABLE public.tugas_submission ADD COLUMN file_url TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='tugas_submission' AND column_name='link_url') THEN
        ALTER TABLE public.tugas_submission ADD COLUMN link_url TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='tugas_submission' AND column_name='catatan') THEN
        ALTER TABLE public.tugas_submission ADD COLUMN catatan TEXT;
    END IF;
END $$;

-- RLS Policies
ALTER TABLE public.tugas_submission ENABLE ROW LEVEL SECURITY;

-- Mahasiswa can insert their own submission
CREATE POLICY "Mahasiswa can insert own submission" ON public.tugas_submission
    FOR INSERT TO authenticated
    WITH CHECK (auth.uid() = mahasiswa_id);

-- Mahasiswa can view their own submission
CREATE POLICY "Mahasiswa can view own submission" ON public.tugas_submission
    FOR SELECT TO authenticated
    USING (auth.uid() = mahasiswa_id);

-- Dosen can view submissions for tasks they created (indirectly via tugas table)
-- This might be complex, simplified version: Dosen can view all submissions (if role check)
-- OR specific check:
CREATE POLICY "Dosen can view submissions of their class" ON public.tugas_submission
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.tugas t
            WHERE t.id = tugas_submission.tugas_id
            AND t.dosen_id = auth.uid()
        )
    );

-- Dosen can update (grade) submissions
CREATE POLICY "Dosen can update submissions" ON public.tugas_submission
    FOR UPDATE TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.tugas t
            WHERE t.id = tugas_submission.tugas_id
            AND t.dosen_id = auth.uid()
        )
    );
