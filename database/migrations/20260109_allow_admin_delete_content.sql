-- Allow Admin to DELETE Materi
DROP POLICY IF EXISTS "Admin delete materi" ON public.materi;
CREATE POLICY "Admin delete materi" ON public.materi
FOR DELETE TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role = 'admin'
  )
);

-- Allow Admin to DELETE Kuis
DROP POLICY IF EXISTS "Admin delete kuis" ON public.kuis;
CREATE POLICY "Admin delete kuis" ON public.kuis
FOR DELETE TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role = 'admin'
  )
);

-- Allow Admin to UPDATE Kuis
DROP POLICY IF EXISTS "Admin update kuis" ON public.kuis;
CREATE POLICY "Admin update kuis" ON public.kuis
FOR UPDATE TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role = 'admin'
  )
);

-- Allow Admin to UPDATE Materi
DROP POLICY IF EXISTS "Admin update materi" ON public.materi;
CREATE POLICY "Admin update materi" ON public.materi
FOR UPDATE TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role = 'admin'
  )
);
