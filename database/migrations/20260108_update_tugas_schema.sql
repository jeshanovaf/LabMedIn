-- Update tugas table to match materi structure
ALTER TABLE public.tugas 
ADD COLUMN IF NOT EXISTS deskripsi TEXT,
ADD COLUMN IF NOT EXISTS tipe TEXT DEFAULT 'teks', -- teks, file, link
ADD COLUMN IF NOT EXISTS file_url TEXT,
ADD COLUMN IF NOT EXISTS link_url TEXT;

-- Create index for performance if needed
CREATE INDEX IF NOT EXISTS idx_tugas_tipe ON public.tugas(tipe);
