-- Create a secure function to fetch student classes
-- This bypasses RLS recursion issues by running as the database owner (SECURITY DEFINER)

CREATE OR REPLACE FUNCTION public.get_student_classes(p_student_id UUID)
RETURNS TABLE (
    kelas_id UUID,
    kelas_nama TEXT,
    kelas_jadwal TEXT,
    kelas_kode TEXT,
    dosen_full_name TEXT,
    dosen_email TEXT
) 
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        km.kelas_id,
        k.nama AS kelas_nama,
        k.jadwal AS kelas_jadwal,
        k.kode AS kelas_kode,
        p.full_name AS dosen_full_name,
        p.email AS dosen_email
    FROM 
        public.kelas_mahasiswa km
    JOIN 
        public.kelas k ON km.kelas_id = k.id
    LEFT JOIN 
        public.profiles p ON k.dosen_id = p.id
    WHERE 
        km.mahasiswa_id = p_student_id
    ORDER BY 
        km.created_at DESC;
END;
$$;
