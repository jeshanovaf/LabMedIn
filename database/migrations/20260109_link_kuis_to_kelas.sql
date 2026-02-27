-- Link Kuis to Kelas
-- This allows a quiz to be assigned to a specific class, so grades appear in that class's gradebook.

-- 1. Add kelas_id column to kuis
ALTER TABLE public.kuis 
ADD COLUMN IF NOT EXISTS kelas_id UUID REFERENCES public.kelas(id) ON DELETE SET NULL;

-- 2. Index for performance
CREATE INDEX IF NOT EXISTS idx_kuis_kelas_id ON public.kuis(kelas_id);

-- 3. Update RLS (if needed)
-- If we have policies on kuis, ensure they allow reading if user is in the class?
-- Currently "Public kuis access" is true for SELECT. So it's fine.
-- Dosen policies check 'dosen_id', which is still valid.
