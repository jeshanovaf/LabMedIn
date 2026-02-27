-- Enable RLS
ALTER TABLE public.materi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tugas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tugas_submission ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Ensure dosen_id exists in materi and tugas
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'materi' AND column_name = 'dosen_id') THEN
        ALTER TABLE public.materi ADD COLUMN dosen_id uuid REFERENCES auth.users(id);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'tugas' AND column_name = 'dosen_id') THEN
        ALTER TABLE public.tugas ADD COLUMN dosen_id uuid REFERENCES auth.users(id);
    END IF;
END $$;

-- 1. PROFILES
DROP POLICY IF EXISTS "Public profiles access" ON public.profiles;
CREATE POLICY "Public profiles access" ON public.profiles
FOR SELECT TO authenticated
USING (true);

-- 2. MATERI
DROP POLICY IF EXISTS "Dosen manage materi" ON public.materi;
DROP POLICY IF EXISTS "Public view materi" ON public.materi;

-- Dosen full access to their own materi
CREATE POLICY "Dosen manage materi" ON public.materi
FOR ALL TO authenticated
USING (auth.uid() = dosen_id)
WITH CHECK (auth.uid() = dosen_id);

-- Students (and others) can view materi
CREATE POLICY "Public view materi" ON public.materi
FOR SELECT TO authenticated
USING (true);

-- 3. TUGAS
DROP POLICY IF EXISTS "Dosen manage tugas" ON public.tugas;
DROP POLICY IF EXISTS "Public view tugas" ON public.tugas;

-- Dosen full access to their own tugas
CREATE POLICY "Dosen manage tugas" ON public.tugas
FOR ALL TO authenticated
USING (auth.uid() = dosen_id)
WITH CHECK (auth.uid() = dosen_id);

-- Students can view tugas
CREATE POLICY "Public view tugas" ON public.tugas
FOR SELECT TO authenticated
USING (true);

-- 4. TUGAS SUBMISSION
DROP POLICY IF EXISTS "Mahasiswa manage submission" ON public.tugas_submission;
DROP POLICY IF EXISTS "Dosen view submissions" ON public.tugas_submission;
DROP POLICY IF EXISTS "Dosen grade submissions" ON public.tugas_submission;

-- Mahasiswa can manage their own submissions
CREATE POLICY "Mahasiswa manage submission" ON public.tugas_submission
FOR ALL TO authenticated
USING (auth.uid() = mahasiswa_id)
WITH CHECK (auth.uid() = mahasiswa_id);

-- Dosen can view submissions for their tugas
CREATE POLICY "Dosen view submissions" ON public.tugas_submission
FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.tugas
    WHERE tugas.id = tugas_submission.tugas_id
    AND tugas.dosen_id = auth.uid()
  )
);

-- Dosen can grade (update) submissions for their tugas
CREATE POLICY "Dosen grade submissions" ON public.tugas_submission
FOR UPDATE TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.tugas
    WHERE tugas.id = tugas_submission.tugas_id
    AND tugas.dosen_id = auth.uid()
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.tugas
    WHERE tugas.id = tugas_submission.tugas_id
    AND tugas.dosen_id = auth.uid()
  )
);
