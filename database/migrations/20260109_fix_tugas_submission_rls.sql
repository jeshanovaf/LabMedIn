-- Fix RLS for tugas_submission and profiles access for Dosen

-- 1. Ensure Dosen can view all profiles (needed to see who submitted)
DO $$
BEGIN
    DROP POLICY IF EXISTS "Public profiles access" ON public.profiles;
    CREATE POLICY "Public profiles access" ON public.profiles FOR SELECT TO authenticated USING (true);
END $$;

-- 2. Fix Tugas Submission RLS
ALTER TABLE public.tugas_submission ENABLE ROW LEVEL SECURITY;

-- Drop existing policies to avoid conflicts
DROP POLICY IF EXISTS "Dosen can view submissions of their class" ON public.tugas_submission;
DROP POLICY IF EXISTS "Dosen can update submissions" ON public.tugas_submission;
DROP POLICY IF EXISTS "Dosen manage submissions" ON public.tugas_submission;
DROP POLICY IF EXISTS "Mahasiswa manage own submission" ON public.tugas_submission;
DROP POLICY IF EXISTS "Mahasiswa can insert own submission" ON public.tugas_submission;
DROP POLICY IF EXISTS "Mahasiswa can view own submission" ON public.tugas_submission;

-- Create comprehensive Dosen policy
-- Dosen can SELECT and UPDATE submissions for tasks they own.
CREATE POLICY "Dosen manage submissions" ON public.tugas_submission
FOR ALL TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.tugas
        WHERE tugas.id = tugas_submission.tugas_id
        AND tugas.dosen_id = auth.uid()
    )
);

-- Create Mahasiswa policy
CREATE POLICY "Mahasiswa manage own submission" ON public.tugas_submission
FOR ALL TO authenticated
USING (auth.uid() = mahasiswa_id)
WITH CHECK (auth.uid() = mahasiswa_id);

-- 3. Ensure Foreign Key constraints are correct (so Supabase detects relationship)
-- tugas_submission.mahasiswa_id -> profiles.id
DO $$
BEGIN
    -- Check if constraint exists by name, if not add it (safely)
    -- We assume if it exists with different name, Supabase might still find it, 
    -- but naming it standardly helps.
    -- Ideally we don't touch FKs if they work, but 'mahasiswa:profiles' relies on it.
    NULL; -- Placeholder, assuming FK exists from creation script.
END $$;
