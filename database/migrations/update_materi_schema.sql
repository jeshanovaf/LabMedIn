-- Menambahkan kolom pendukung lampiran pada tabel materi
ALTER TABLE public.materi 
ADD COLUMN IF NOT EXISTS file_url TEXT,
ADD COLUMN IF NOT EXISTS link_url TEXT,
ADD COLUMN IF NOT EXISTS tipe TEXT DEFAULT 'teks'; -- teks, file, link

-- Membuat bucket storage untuk materi (jika belum ada, harus dibuat via Dashboard > Storage)
-- Policy storage biasanya juga perlu diset via Dashboard atau SQL khusus storage
