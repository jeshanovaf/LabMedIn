-- Fix relationship between hasil_kuis and profiles for Supabase joins
-- Currently hasil_kuis.mahasiswa_id references auth.users(id)
-- We need it to reference public.profiles(id) to allow joining profiles in queries

-- 1. Drop the existing foreign key constraint (referencing auth.users)
ALTER TABLE public.hasil_kuis
DROP CONSTRAINT IF EXISTS hasil_kuis_mahasiswa_id_fkey;

-- 2. Add new foreign key constraint referencing public.profiles
-- This enables Supabase to detect the relationship for:
-- .select('*, mahasiswa:profiles(*)')
ALTER TABLE public.hasil_kuis
ADD CONSTRAINT hasil_kuis_mahasiswa_id_fkey
FOREIGN KEY (mahasiswa_id) REFERENCES public.profiles(id) ON DELETE CASCADE;
