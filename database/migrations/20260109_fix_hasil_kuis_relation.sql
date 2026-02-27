DO $$
BEGIN
    -- Add FK to profiles if not exists to enable join
    -- This allows selecting profiles data when querying hasil_kuis via PostgREST
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.table_constraints 
        WHERE constraint_name = 'fk_hasil_kuis_profiles'
    ) THEN
        ALTER TABLE public.hasil_kuis 
        ADD CONSTRAINT fk_hasil_kuis_profiles 
        FOREIGN KEY (mahasiswa_id) 
        REFERENCES public.profiles(id) 
        ON DELETE CASCADE;
    END IF;
END $$;
