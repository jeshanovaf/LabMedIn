-- Add deadline column to kuis and tugas tables

-- Add deadline column to kuis table if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='deadline') THEN
        ALTER TABLE public.kuis ADD COLUMN deadline TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;

-- Add deadline column to tugas table if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='tugas' AND column_name='deadline') THEN
        ALTER TABLE public.tugas ADD COLUMN deadline TIMESTAMP WITH TIME ZONE;
    END IF;
END $$;
