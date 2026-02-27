DO $$
BEGIN
    -- Ensure kelas.dosen_id references profiles.id for easy joining
    -- This enables selecting dosen profile when querying kelas
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'fk_kelas_dosen_profiles'
    ) THEN
        -- Check if foreign key exists under different name or just add it
        -- We assume dosen_id references auth.users currently.
        -- Adding reference to profiles is safe if profiles.id = auth.users.id
        ALTER TABLE public.kelas 
        ADD CONSTRAINT fk_kelas_dosen_profiles 
        FOREIGN KEY (dosen_id) 
        REFERENCES public.profiles(id) 
        ON DELETE CASCADE;
    END IF;

    -- Ensure RLS enabled on kelas_mahasiswa
    ALTER TABLE public.kelas_mahasiswa ENABLE ROW LEVEL SECURITY;

    -- Allow mahasiswa to insert (join class)
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies 
        WHERE tablename = 'kelas_mahasiswa' 
        AND policyname = 'Mahasiswa can join class'
    ) THEN
        CREATE POLICY "Mahasiswa can join class" ON public.kelas_mahasiswa
        FOR INSERT TO authenticated
        WITH CHECK (auth.uid() = mahasiswa_id);
    END IF;

    -- Allow mahasiswa to view their own classes
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies 
        WHERE tablename = 'kelas_mahasiswa' 
        AND policyname = 'Mahasiswa can view own classes'
    ) THEN
        CREATE POLICY "Mahasiswa can view own classes" ON public.kelas_mahasiswa
        FOR SELECT TO authenticated
        USING (auth.uid() = mahasiswa_id);
    END IF;
END $$;
