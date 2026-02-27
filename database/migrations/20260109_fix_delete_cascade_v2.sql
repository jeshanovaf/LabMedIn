-- Fix for "Delete not working" issue (Cascade Delete only)
-- Use this script if the previous one failed with "policy already exists"

-- 1. Ensure Foreign Keys have ON DELETE CASCADE for Soal
-- This ensures that when a Kuis is deleted, its questions are also deleted.
ALTER TABLE public.soal 
DROP CONSTRAINT IF EXISTS soal_kuis_id_fkey;

ALTER TABLE public.soal 
ADD CONSTRAINT soal_kuis_id_fkey 
FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;

-- 2. Ensure Foreign Keys have ON DELETE CASCADE for Hasil Kuis
-- This ensures that when a Kuis is deleted, its results are also deleted.
ALTER TABLE public.hasil_kuis 
DROP CONSTRAINT IF EXISTS hasil_kuis_kuis_id_fkey;

ALTER TABLE public.hasil_kuis 
ADD CONSTRAINT hasil_kuis_kuis_id_fkey 
FOREIGN KEY (kuis_id) REFERENCES public.kuis(id) ON DELETE CASCADE;
