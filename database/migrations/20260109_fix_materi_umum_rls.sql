-- Create materi_umum table if not exists
CREATE TABLE IF NOT EXISTS public.materi_umum (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    judul TEXT NOT NULL,
    deskripsi TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Enable RLS
ALTER TABLE public.materi_umum ENABLE ROW LEVEL SECURITY;

-- Drop existing policies to avoid conflicts
DROP POLICY IF EXISTS "Authenticated read materi_umum" ON public.materi_umum;
DROP POLICY IF EXISTS "Admin manage materi_umum" ON public.materi_umum;

-- Create policies

-- 1. All authenticated users can view materi_umum
CREATE POLICY "Authenticated read materi_umum" ON public.materi_umum
FOR SELECT
TO authenticated
USING (true);

-- 2. Only admins can insert/update/delete materi_umum
CREATE POLICY "Admin manage materi_umum" ON public.materi_umum
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'admin'
    )
);
