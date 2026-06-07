# Fix Admin Login Issues

## Current Problem
You're getting "Invalid login credentials" when trying to login as admin.

## Solution Steps

### Step 1: Make Sure You've Signed Up First
**IMPORTANT:** You must sign up in the app BEFORE you can make yourself an admin!

1. Go to the app
2. Click "Sign Up" 
3. Use email: `awosusijeremiah@gmail.com` (or whatever email you want)
4. Create a password
5. Complete your profile

### Step 2: Make Yourself Admin in Supabase

1. Go to Supabase Dashboard → SQL Editor
2. Run this query (replace with YOUR actual email):

```sql
-- First, check what email you actually used
SELECT email FROM auth.users;

-- Then make yourself admin (use the email from above)
UPDATE profiles 
SET is_admin = TRUE 
WHERE id = (SELECT id FROM auth.users WHERE email = 'awosusijeremiah@gmail.com');
```

**OR** if that doesn't work, use this:

```sql
INSERT INTO profiles (id, name, email, is_admin)
SELECT id, email, email, TRUE
FROM auth.users
WHERE email = 'awosusijeremiah@gmail.com'
ON CONFLICT (id) DO UPDATE SET is_admin = TRUE;
```

### Step 3: Verify You're Admin

Run this to check:

```sql
SELECT email, is_admin FROM profiles 
WHERE email = 'awosusijeremiah@gmail.com';
```

You should see `is_admin = true`.

### Step 4: Login to Admin Panel

1. **Sign out** of the app if you're logged in
2. Go to **Sign In** screen
3. Click **"Admin Login"** at the bottom
4. Enter your email and password
5. You should now be able to access the admin dashboard

## Common Issues

### "Invalid login credentials"
- Make sure you're using the **exact same email** you signed up with
- Check for typos in the email
- Make sure you've completed the signup process

### "User not found" in SQL
- You haven't signed up yet - go sign up first!
- Check the email spelling matches exactly

### Can login but can't access admin panel
- Run the SQL query to make yourself admin
- Make sure `is_admin = TRUE` in the profiles table
- Sign out and sign in again after making yourself admin

## Quick Checklist

- [ ] Signed up in the app with your email
- [ ] Completed your profile
- [ ] Ran the SQL query to make yourself admin
- [ ] Verified `is_admin = TRUE` in database
- [ ] Signed out and signed back in
- [ ] Clicked "Admin Login" button
- [ ] Using the correct email and password



























