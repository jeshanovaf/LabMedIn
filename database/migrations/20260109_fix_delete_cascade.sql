-- Fix for "Delete not working" issue
-- 1. Ensure Foreign Keys have ON DELETE CASCADE
-- This ensures that when a Kuis is deleted, all related Soal and Hasil are also deleted automatically.

ALTER TABLE public.soal 
DROP CONSTRAINT IF EXISTS soal_kuis_id_fkey;

ALTER TABLE public.soal 
ADD CONSTRAINT soal_kuis_id_fkey 
FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

ALTER TABLE public.hasil_kuis 
DROP CONSTRAINT IF EXISTS hasil_kuis_kuis_id_fkey;

ALTER TABLE public.hasil_kuis 
ADD CONSTRAINT hasil_kuis_kuis_id_fkey 
FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

-- 2. Re-apply RLS policies for DELETE (just in case)
ALTER TABLE public.kuis ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Dosen delete kuis" ON public.kuis;

CREATE POLICY "Dosen delete kuis" ON public.kuis
    FOR DELETE
    TO authenticated
    USING (auth.uid() = dosen_id);
