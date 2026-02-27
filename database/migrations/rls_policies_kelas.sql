-- 1. Aktifkan RLS pada tabel kelas (jika belum)
ALTER TABLE public.kelas ENABLE ROW LEVEL SECURITY;

-- Hapus policy lama jika ada (untuk reset aturan agar tidak duplikat)
DROP POLICY IF EXISTS "Enable read access for authenticated users" ON public.kelas;
DROP POLICY IF EXISTS "Enable insert for owners" ON public.kelas;
DROP POLICY IF EXISTS "Enable update for owners" ON public.kelas;
DROP POLICY IF EXISTS "Enable delete for owners" ON public.kelas;
DROP POLICY IF EXISTS "kelas_select" ON public.kelas;
DROP POLICY IF EXISTS "kelas_insert" ON public.kelas;
DROP POLICY IF EXISTS "kelas_update" ON public.kelas;
DROP POLICY IF EXISTS "kelas_delete" ON public.kelas;

-- 2. POLICY SELECT (Melihat Data)
-- Mengizinkan semua user yang login (authenticated) untuk melihat daftar kelas.
-- Ini PENTING agar Mahasiswa bisa mencari/melihat kelas untuk di-join.
-- Jika Anda ingin hanya dosen pemilik yang bisa lihat, ganti USING (true) menjadi USING (auth.uid() = dosen_id)
CREATE POLICY "Enable read access for authenticated users"
ON public.kelas
FOR SELECT
TO authenticated
USING (true);

-- 3. POLICY INSERT (Menambah Data)
-- Hanya mengizinkan insert jika dosen_id yang dimasukkan sesuai dengan ID user yang login.
CREATE POLICY "Enable insert for owners"
ON public.kelas
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = dosen_id);

-- 4. POLICY UPDATE (Edit Data)
-- Hanya mengizinkan update pada baris dimana dosen_id sesuai dengan ID user yang login.
CREATE POLICY "Enable update for owners"
ON public.kelas
FOR UPDATE
TO authenticated
USING (auth.uid() = dosen_id)
WITH CHECK (auth.uid() = dosen_id);

-- 5. POLICY DELETE (Hapus Data)
-- Hanya mengizinkan delete pada baris dimana dosen_id sesuai dengan ID user yang login.
CREATE POLICY "Enable delete for owners"
ON public.kelas
FOR DELETE
TO authenticated
USING (auth.uid() = dosen_id);
