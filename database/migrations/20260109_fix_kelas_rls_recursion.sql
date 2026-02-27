-- NUCLEAR FIX FOR KELAS RLS RECURSION
-- This script deletes ALL policies on 'kelas' and 'kelas_mahasiswa' to ensure no recursive/bad policies remain.
-- Then it recreates the correct policies.

-- 1. DROP ALL POLICIES ON KELAS
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'kelas' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.kelas';
    END LOOP;
END $$;

-- 2. DROP ALL POLICIES ON KELAS_MAHASISWA
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'kelas_mahasiswa' AND schemaname = 'public') LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || r.policyname || '" ON public.kelas_mahasiswa';
    END LOOP;
END $$;

-- 3. Recreate Policies for KELAS
ALTER TABLE public.kelas ENABLE ROW LEVEL SECURITY;

-- Everyone can see classes (needed for students to find class by code)
CREATE POLICY "Public kelas access" ON public.kelas FOR SELECT TO authenticated USING (true);

-- Only dosen can manage their classes
CREATE POLICY "Dosen insert kelas" ON public.kelas FOR INSERT TO authenticated WITH CHECK (auth.uid() = dosen_id);
CREATE POLICY "Dosen update kelas" ON public.kelas FOR UPDATE TO authenticated USING (auth.uid() = dosen_id);
CREATE POLICY "Dosen delete kelas" ON public.kelas FOR DELETE TO authenticated USING (auth.uid() = dosen_id);

-- 4. Recreate Policies for KELAS_MAHASISWA
ALTER TABLE public.kelas_mahasiswa ENABLE ROW LEVEL SECURITY;

-- SELECT: Student sees own entries, Dosen sees entries for their classes
CREATE POLICY "View kelas_mahasiswa" ON public.kelas_mahasiswa 
FOR SELECT TO authenticated 
USING (
    mahasiswa_id = auth.uid() 
    OR 
    EXISTS (
        SELECT 1 FROM public.kelas 
        WHERE kelas.id = kelas_mahasiswa.kelas_id 
        AND kelas.dosen_id = auth.uid()
    )
);

-- INSERT: Student can join class
CREATE POLICY "Join kelas" ON public.kelas_mahasiswa 
FOR INSERT TO authenticated 
WITH CHECK (mahasiswa_id = auth.uid());

-- DELETE: Student can leave, Dosen can remove
CREATE POLICY "Delete kelas_mahasiswa" ON public.kelas_mahasiswa 
FOR DELETE TO authenticated 
USING (
    mahasiswa_id = auth.uid() 
    OR 
    EXISTS (
        SELECT 1 FROM public.kelas 
        WHERE kelas.id = kelas_mahasiswa.kelas_id 
        AND kelas.dosen_id = auth.uid()
    )
);
