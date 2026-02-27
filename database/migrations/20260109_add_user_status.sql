-- Add status column to profiles for Approval/Block logic
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active'; -- 'pending', 'active', 'blocked'

-- Update RLS policies to respect status (optional, but good practice)
-- For now, we assume the frontend handles the check or we add a policy later if needed.
