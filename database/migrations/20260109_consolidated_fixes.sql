-- CONSOLIDATED FIX SCRIPT (Run this to be 100% sure everything is correct)

-- 1. Ensure columns exist (tipe, kode, dosen_id)
DO $$
BEGIN
    -- Add tipe to kuis
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='tipe') THEN
        ALTER TABLE public.kuis ADD COLUMN tipe TEXT DEFAULT 'campuran'; 
    END IF;
    -- Add kode to kuis
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='kode') THEN
        ALTER TABLE public.kuis ADD COLUMN kode TEXT;
    END IF;
    -- Add dosen_id to kuis
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='dosen_id') THEN
        ALTER TABLE public.kuis ADD COLUMN dosen_id UUID REFERENCES auth.users(id);
    END IF;
    -- Add tipe to soal
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='soal' AND column_name='tipe') THEN
        ALTER TABLE public.soal ADD COLUMN tipe TEXT DEFAULT 'pg'; 
    END IF;
END $$;

-- 2. Fix Foreign Key Constraints (Ensure Cascade Delete)
ALTER TABLE public.soal DROP CONSTRAINT IF EXISTS soal_kuis_id_fkey;
ALTER TABLE public.soal ADD CONSTRAINT soal_kuis_id_fkey FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

ALTER TABLE public.hasil_kuis DROP CONSTRAINT IF EXISTS hasil_kuis_kuis_id_fkey;
ALTER TABLE public.hasil_kuis ADD CONSTRAINT hasil_kuis_kuis_id_fkey FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

-- 3. Fix RLS Policies (Prevent recursion & Allow correct access)
ALTER TABLE public.kuis ENABLE ROW LEVEL SECURITY;

-- Drop old/bad policies
DROP POLICY IF EXISTS "Enable read access for all users" ON public.kuis;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.kuis;
DROP POLICY IF EXISTS "Dosen select kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen insert kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen update kuis" ON public.kuis;
DROP POLICY IF EXISTS "Dosen delete kuis" ON public.kuis;
DROP POLICY IF EXISTS "Public kuis access" ON public.kuis;

-- Recreate correct policies
CREATE POLICY "Public kuis access" ON public.kuis FOR SELECT USING (true);
CREATE POLICY "Dosen insert kuis" ON public.kuis FOR INSERT TO authenticated WITH CHECK (auth.uid() = dosen_id);
CREATE POLICY "Dosen update kuis" ON public.kuis FOR UPDATE TO authenticated USING (auth.uid() = dosen_id);
CREATE POLICY "Dosen delete kuis" ON public.kuis FOR DELETE TO authenticated USING (auth.uid() = dosen_id);
