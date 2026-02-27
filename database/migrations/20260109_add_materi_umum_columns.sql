-- Add columns to materi_umum for richer content
ALTER TABLE public.materi_umum 
ADD COLUMN IF NOT EXISTS tipe TEXT DEFAULT 'teks', -- 'teks', 'file', 'link'
ADD COLUMN IF NOT EXISTS file_url TEXT,
ADD COLUMN IF NOT EXISTS link_url TEXT;

-- Update RLS policies if needed (already covered by "Admin manage materi_umum")
-- No changes needed for RLS as the existing policy covers ALL operations for admins.
