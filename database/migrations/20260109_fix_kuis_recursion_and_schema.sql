-- Fix for "stack depth limit exceeded" and missing columns on kuis table

-- 1. Ensure dosen_id column exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='dosen_id') THEN
        ALTER TABLE public.kuis ADD COLUMN dosen_id UUID REFERENCES auth.users(id);
    END IF;
END $$;

-- 2. Reset RLS Policies on kuis table to prevent recursion
ALTER TABLE public.kuis ENABLE ROW LEVEL SECURITY;

-- Drop all known/potential policies to clear the slate
DROP POLICY IF EXISTS "Enable read access for all users" ON public.kuis;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.kuis;
DROP POLICY IF EXISTS "Enable update for users based on email" ON public.kuis;
DROP POLICY IF EXISTS "Enable delete for users based on user_id" ON public.kuis;
DROP POLICY IF EXISTS "Dosen select kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen insert kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen update kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen delete kuis" ON public.kuis;
DROP POLICY IF EXISTS "Public kuis access" ON public.kuis;

-- Create clean, non-recursive policies

-- SELECT: Allow everyone to read kuis (needed for students to join by code, and dosen to list them)
-- Using 'true' prevents recursion by avoiding subqueries
CREATE POLICY "Public kuis access" ON public.kuis
    FOR SELECT
    USING (true);

-- INSERT: Authenticated users can insert, must be owner
CREATE POLICY "Dosen insert kuis" ON public.kuis
    FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = dosen_id);

-- UPDATE: Only owner
CREATE POLICY "Dosen update kuis" ON public.kuis
    FOR UPDATE
    TO authenticated
    USING (auth.uid() = dosen_id);

-- DELETE: Only owner
CREATE POLICY "Dosen delete kuis" ON public.kuis
    FOR DELETE
    TO authenticated
    USING (auth.uid() = dosen_id);
