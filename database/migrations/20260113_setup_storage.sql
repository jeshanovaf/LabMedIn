-- 1. Create the bucket 'materi_files' if it doesn't exist
INSERT INTO storage.buckets (id, name, public)
VALUES ('materi_files', 'materi_files', true)
ON CONFLICT (id) DO NOTHING;

-- 2. (REMOVED) ALTER TABLE skipped because RLS is already enabled by default.
-- Attempting to run it causes 'must be owner' error.

-- 3. DROP existing policies to avoid conflicts
DROP POLICY IF EXISTS "Public Access" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Upload" ON storage.objects;
DROP POLICY IF EXISTS "Owner Update" ON storage.objects;
DROP POLICY IF EXISTS "Owner Delete" ON storage.objects;

-- 4. Policy: Allow Public Read Access (so students can download)
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
TO public
USING ( bucket_id = 'materi_files' );

-- 5. Policy: Allow Authenticated Users (Dosen/Admin) to Upload
CREATE POLICY "Authenticated Upload"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK ( bucket_id = 'materi_files' );

-- 6. Policy: Allow Owners to Update/Delete their own files
CREATE POLICY "Owner Update"
ON storage.objects FOR UPDATE
TO authenticated
USING ( bucket_id = 'materi_files' AND auth.uid() = owner );

CREATE POLICY "Owner Delete"
ON storage.objects FOR DELETE
TO authenticated
USING ( bucket_id = 'materi_files' AND auth.uid() = owner );
