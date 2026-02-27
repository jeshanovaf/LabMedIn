-- Add tipe column to kuis table if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='tipe') THEN
        ALTER TABLE public.kuis ADD COLUMN tipe TEXT DEFAULT 'campuran'; -- pg, esai, campuran
    END IF;
    -- Also ensure kode column exists (it should, but for safety)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='kuis' AND column_name='kode') THEN
        ALTER TABLE public.kuis ADD COLUMN kode TEXT;
    END IF;
END $$;

-- Add tipe column to soal table if not exists
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='soal' AND column_name='tipe') THEN
        ALTER TABLE public.soal ADD COLUMN tipe TEXT DEFAULT 'pg'; -- pg, esai
    END IF;
END $$;
