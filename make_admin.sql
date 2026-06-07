-- Make Yourself an Admin
-- Run this query in your Supabase SQL Editor

-- Option 1: If your profile already exists (you've completed your profile)
UPDATE profiles 
SET is_admin = TRUE 
WHERE id = (SELECT id FROM auth.users WHERE email = 'awosusijeremiah1@gmail.com');

-- Option 2: If your profile doesn't exist yet (run this instead)
-- This will create your profile and make you an admin at the same time
INSERT INTO profiles (id, name, email, is_admin)
SELECT id, email, email, TRUE
FROM auth.users
WHERE email = 'awosusijeremiah1@gmail.com'
ON CONFLICT (id) DO UPDATE SET is_admin = TRUE;



























