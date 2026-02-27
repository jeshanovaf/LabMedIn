-- NUCLEAR FIX FOR RLS RECURSION
-- This script deletes ALL policies on 'kuis' and 'soal' tables to ensure no recursive/bad policies remain.
-- Then it recreates the correct policies.

-- 1. DROP ALL POLICIES ON KUIS (Dynamic SQL to catch any name)
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'kuis' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.kuis';
    END LOOP;
END $$;

-- 2. DROP ALL POLICIES ON SOAL
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'soal' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.soal';
    END LOOP;
END $$;

-- 3. DROP ALL POLICIES ON HASIL_KUIS
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'hasil_kuis' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.hasil_kuis';
    END LOOP;
END $$;

-- 4. Recreate Policies for KUIS
ALTER TABLE public.kuis ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public kuis access" ON public.kuis FOR SELECT USING (true);
CREATE POLICY "Dosen insert kuis" ON public.kuis FOR INSERT TO authenticated WITH CHECK (auth.uid() = dosen_id);
CREATE POLICY "Dosen update kuis" ON public.kuis FOR UPDATE TO authenticated USING (auth.uid() = dosen_id);
CREATE POLICY "Dosen delete kuis" ON public.kuis FOR DELETE TO authenticated USING (auth.uid() = dosen_id);

-- 5. Recreate Policies for SOAL (Simple ownership check via join is expensive, so we might rely on kuis ownership for modifications)
-- For now, let's allow read for all authenticated (students need to see questions)
-- And allow write only if user is owner of the parent kuis?
-- To avoid recursion, we won't query kuis in the policy if possible, OR we ensure kuis policy is non-recursive (which we just did).

ALTER TABLE public.soal ENABLE ROW LEVEL SECURITY;

-- Read access: All authenticated users can read questions
CREATE POLICY "Read soal authenticated" ON public.soal FOR SELECT TO authenticated USING (true);

-- Write access: Dosen can insert/update/delete questions
-- We use a subquery to check if the user owns the kuis.
-- Since "Public kuis access" is USING (true), this subquery is safe (no recursion back to soal).
CREATE POLICY "Dosen manage soal" ON public.soal 
FOR ALL 
TO authenticated 
USING (
    EXISTS (
        SELECT 1 FROM public.kuis 
        WHERE kuis.id = soal.kuis_id 
        AND kuis.dosen_id = auth.uid()
    )
);

-- 6. Ensure Foreign Keys (Cascade Delete)
ALTER TABLE public.soal DROP CONSTRAINT IF EXISTS soal_kuis_id_fkey;
ALTER TABLE public.soal ADD CONSTRAINT soal_kuis_id_fkey FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

ALTER TABLE public.hasil_kuis DROP CONSTRAINT IF EXISTS hasil_kuis_kuis_id_fkey;
ALTER TABLE public.hasil_kuis ADD CONSTRAINT hasil_kuis_kuis_id_fkey FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

-- 7. Ensure Columns Exist (Safety check)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='dosen_id') THEN
        ALTER TABLE public.kuis ADD COLUMN dosen_id UUID REFERENCES auth.users(id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='tipe') THEN
        ALTER TABLE public.kuis ADD COLUMN tipe TEXT DEFAULT 'campuran'; 
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='kode') THEN
        ALTER TABLE public.kuis ADD COLUMN kode TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='soal' AND column_name='tipe') THEN
        ALTER TABLE public.soal ADD COLUMN tipe TEXT DEFAULT 'pg'; 
    END IF;
END $$;
