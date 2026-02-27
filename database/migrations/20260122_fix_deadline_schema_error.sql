-- Fix 'Could not find the deadline column' error
-- Run this in Supabase SQL Editor

-- 1. Ensure 'deadline' exists in 'kuis'
ALTER TABLE public.kuis ADD COLUMN IF NOT EXISTS deadline TIMESTAMP WITH TIME ZONE;

-- 2. Ensure 'deadline' exists in 'tugas'
ALTER TABLE public.tugas ADD COLUMN IF NOT EXISTS deadline TIMESTAMP WITH TIME ZONE;

-- 3. Refresh schema cache
NOTIFY pgrst, 'reload schema';
