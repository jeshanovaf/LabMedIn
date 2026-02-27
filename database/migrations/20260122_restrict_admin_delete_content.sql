-- Revoke Admin DELETE privileges (User Request: "tidak bisa menghapus di kurasi konten")
-- But allow them to continue managing (Update/Edit) if they have permission.

-- 1. Materi
DROP POLICY IF EXISTS "Admin delete materi" ON public.materi;

-- 2. Kuis
DROP POLICY IF EXISTS "Admin delete kuis" ON public.kuis;

-- 3. Tugas (Safety check)
DROP POLICY IF EXISTS "Admin delete tugas" ON public.tugas;
