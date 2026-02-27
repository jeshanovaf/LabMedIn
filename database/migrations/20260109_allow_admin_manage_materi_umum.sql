-- Allow Admin to MANAGE Materi Umum
ALTER TABLE public.materi_umum ENABLE ROW LEVEL SECURITY;

-- Policy: Admin can do anything on materi_umum
DROP POLICY IF EXISTS "Admin manage materi_umum" ON public.materi_umum;
CREATE POLICY "Admin manage materi_umum" ON public.materi_umum
FOR ALL TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role = 'admin'
  )
);

-- Policy: Authenticated users (Students/Dosen) can READ materi_umum
DROP POLICY IF EXISTS "Public read materi_umum" ON public.materi_umum;
CREATE POLICY "Public read materi_umum" ON public.materi_umum
FOR SELECT TO authenticated
USING (true);
