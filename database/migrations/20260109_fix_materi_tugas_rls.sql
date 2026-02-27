-- Fix RLS for materi and tugas tables to allow Dosen to manage them

-- 1. Enable RLS
ALTER TABLE public.materi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tugas ENABLE ROW LEVEL SECURITY;

-- 2. Drop existing policies (Clean slate)
DROP POLICY IF EXISTS "Public materi access" ON public.materi;
DROP POLICY IF EXISTS "Dosen manage materi" ON public.materi;
DROP POLICY IF EXISTS "Public tugas access" ON public.tugas;
DROP POLICY IF EXISTS "Dosen manage tugas" ON public.tugas;

-- 3. Create Policies for MATERI
-- SELECT: Authenticated users (Students need to see materials)
CREATE POLICY "Public materi access" ON public.materi 
FOR SELECT TO authenticated 
USING (true);

-- INSERT/UPDATE/DELETE: Dosen only (must own the record)
CREATE POLICY "Dosen manage materi" ON public.materi 
FOR ALL TO authenticated 
USING (auth.uid() = dosen_id)
WITH CHECK (auth.uid() = dosen_id);

-- 4. Create Policies for TUGAS
-- SELECT: Authenticated users
CREATE POLICY "Public tugas access" ON public.tugas 
FOR SELECT TO authenticated 
USING (true);

-- INSERT/UPDATE/DELETE: Dosen only
CREATE POLICY "Dosen manage tugas" ON public.tugas 
FOR ALL TO authenticated 
USING (auth.uid() = dosen_id)
WITH CHECK (auth.uid() = dosen_id);

-- 5. Ensure columns exist (Safety)
DO $$
BEGIN
    -- Materi
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='materi' AND column_name='dosen_id') THEN
        ALTER TABLE public.materi ADD COLUMN dosen_id UUID REFERENCES auth.users(id);
    END IF;

    -- Tugas
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='tugas' AND column_name='dosen_id') THEN
        ALTER TABLE public.tugas ADD COLUMN dosen_id UUID REFERENCES auth.users(id);
    END IF;
END $$;
