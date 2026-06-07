-- QUICK FIX: Make Yourself Admin Right Now
-- Run this in Supabase SQL Editor
-- Replace 'awosusijeremiah1@gmail.com' with your actual email

-- Step 1: Check what email you actually used
SELECT email FROM auth.users;

-- Step 2: Make yourself admin (use the email from Step 1)
-- This will work whether your profile exists or not
INSERT INTO profiles (id, name, email, is_admin)
SELECT id, email, email, TRUE
FROM auth.users
WHERE email = 'awosusijeremiah1@gmail.com'
ON CONFLICT (id) DO UPDATE SET is_admin = TRUE;

-- Step 3: Verify it worked
SELECT email, is_admin, name FROM profiles 
WHERE email = 'awosusijeremiah1@gmail.com';
-- You should see is_admin = true



























