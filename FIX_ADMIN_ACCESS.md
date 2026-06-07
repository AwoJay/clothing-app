# Fix "Access denied. Admin privileges required" Error

## The Problem
You're getting "Access denied. Admin privileges required" because your account isn't marked as admin in the database.

## Quick Fix (3 Steps)

### Step 1: Open Supabase SQL Editor
1. Go to https://supabase.com
2. Open your project
3. Click **SQL Editor** in the left sidebar

### Step 2: Check Your Email
Run this to see what email you signed up with:

```sql
SELECT email FROM auth.users;
```

Copy the exact email address shown.

### Step 3: Make Yourself Admin
Run this query (replace with YOUR email from Step 2):

```sql
INSERT INTO profiles (id, name, email, is_admin)
SELECT id, email, email, TRUE
FROM auth.users
WHERE email = 'awosusijeremiah1@gmail.com'
ON CONFLICT (id) DO UPDATE SET is_admin = TRUE;
```

**Important:** Replace `'awosusijeremiah1@gmail.com'` with the email you see in Step 2.

### Step 4: Verify It Worked
Run this to check:

```sql
SELECT email, is_admin FROM profiles 
WHERE email = 'awosusijeremiah1@gmail.com';
```

You should see `is_admin = true` (or `t`).

### Step 5: Try Admin Login Again
1. **Sign out** of the app completely
2. Go to **Sign In** screen
3. Click **"Admin Login"** at the bottom
4. Enter your email and password
5. You should now access the admin dashboard!

## Alternative: If You Get an Error

If the INSERT query gives an error, try this UPDATE query instead:

```sql
UPDATE profiles 
SET is_admin = TRUE 
WHERE id = (SELECT id FROM auth.users WHERE email = 'awosusijeremiah1@gmail.com');
```

## Still Not Working?

1. **Make sure you've signed up** - You must have an account first
2. **Check the email spelling** - It must match exactly (case-sensitive)
3. **Verify the profiles table exists** - Run `SELECT * FROM profiles LIMIT 1;`
4. **Sign out and sign in again** - After making yourself admin

## Quick Checklist

- [ ] Ran `SELECT email FROM auth.users;` to get your email
- [ ] Ran the INSERT query with your correct email
- [ ] Verified `is_admin = true` in the database
- [ ] Signed out of the app
- [ ] Tried admin login again



























