-- Fix PGRST201 error: Could not embed because more than one relationship was found
-- Problem: Duplicate Foreign Keys on tugas_submission.mahasiswa_id -> profiles.id
-- We will drop the manually named one 'fk_tugas_submission_profiles' and keep the auto-generated one if possible.
-- If 'tugas_submission_mahasiswa_id_fkey' is the one to drop, we will handle that too.

DO $$
BEGIN
    -- Try to drop the explicitly named one first
    IF EXISTS (
        SELECT 1 
        FROM information_schema.table_constraints 
        WHERE constraint_name = 'fk_tugas_submission_profiles' 
        AND table_name = 'tugas_submission'
    ) THEN
        ALTER TABLE public.tugas_submission DROP CONSTRAINT fk_tugas_submission_profiles;
    END IF;

    -- If there are still duplicates, we might need to be more aggressive, 
    -- but usually removing one is enough.
END $$;
