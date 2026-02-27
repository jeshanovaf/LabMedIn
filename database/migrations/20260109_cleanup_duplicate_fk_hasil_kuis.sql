-- Cleanup duplicate foreign key on hasil_kuis
-- We have two FKs pointing to profiles: fk_hasil_kuis_profiles AND hasil_kuis_mahasiswa_id_fkey
-- This causes PGRST201 error (ambiguous relationship)

ALTER TABLE public.hasil_kuis DROP CONSTRAINT IF EXISTS fk_hasil_kuis_profiles;
