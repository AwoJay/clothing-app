# Database Setup Instructions

## Quick Fix for "profiles table does not exist" Error

If you're getting the error that the `profiles` table doesn't exist, follow these steps:

### Option 1: Run Complete Setup (Recommended)

1. Open your Supabase project dashboard
2. Go to **SQL Editor**
3. Open the file `complete_database_setup.sql`
4. Copy the **ENTIRE** contents
5. Paste it into the SQL Editor
6. Click **Run** (or press Ctrl+Enter)

This will create:
- ✅ `profiles` table with `is_admin` column
- ✅ `home_banners` table
- ✅ `categories` table
- ✅ `products` table
- ✅ All necessary security policies
- ✅ Storage bucket for avatars
- ✅ Make your email an admin

### Option 2: Run Scripts Separately

If Option 1 doesn't work, run them in this order:

1. **First**, run `supabase_setup.sql` to create the profiles table
2. **Then**, run `admin_database_setup.sql` to add admin features
3. **Finally**, run this to make yourself admin:

```sql
UPDATE profiles 
SET is_admin = TRUE 
WHERE id = (SELECT id FROM auth.users WHERE email = 'awosusijeremiah1@gmail.com');
```

### If User Doesn't Exist in Profiles Table

If you get an error that the user doesn't exist in profiles, run this instead:

```sql
INSERT INTO profiles (id, name, email, is_admin)
SELECT id, email, email, TRUE
FROM auth.users
WHERE email = 'awosusijeremiah1@gmail.com'
ON CONFLICT (id) DO UPDATE SET is_admin = TRUE;
```

### Verify Setup

After running the scripts, verify everything is set up:

```sql
-- Check if profiles table exists
SELECT * FROM profiles LIMIT 1;

-- Check if you're an admin
SELECT email, is_admin FROM profiles 
WHERE email = 'awosusijeremiah1@gmail.com';

-- Check if other tables exist
SELECT * FROM home_banners LIMIT 1;
SELECT * FROM categories LIMIT 1;
SELECT * FROM products LIMIT 1;
```

### Troubleshooting

**Error: "relation does not exist"**
- Make sure you ran the complete setup script
- Check that you're in the correct database/schema

**Error: "permission denied"**
- Make sure you're running as the postgres role
- Check that RLS policies are created correctly

**Can't make yourself admin**
- Make sure you've signed up and completed your profile first
- The user must exist in `auth.users` table
- Try the INSERT ... ON CONFLICT version if UPDATE doesn't work

