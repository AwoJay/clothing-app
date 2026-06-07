# Fix Database and Image Upload Errors

## Issues Fixed

1. **Category `image_url` column missing** - The database table doesn't have the `image_url` column
2. **Image upload failures** - Storage permissions and error handling improved

## Step 1: Fix Database Schema

**IMPORTANT:** You must run the SQL script to fix the database schema.

1. Go to your Supabase Dashboard
2. Navigate to **SQL Editor**
3. Open the file `fix_database_issues.sql` from this project
4. Copy and paste the entire SQL script into the SQL Editor
5. Click **Run** to execute the script

This will:
- Add the `image_url` column to the `categories` table (if missing)
- Create the `images` storage bucket (if missing)
- Set up proper storage policies for admin image uploads

## Step 2: Verify the Fix

After running the SQL script, verify:

1. **Check categories table:**
   ```sql
   SELECT column_name, data_type 
   FROM information_schema.columns 
   WHERE table_name = 'categories';
   ```
   You should see `image_url` in the results.

2. **Check storage bucket:**
   - Go to **Storage** in Supabase Dashboard
   - You should see an `images` bucket
   - Make sure it's set to **Public**

3. **Check storage policies:**
   - In Storage → `images` bucket → Policies
   - You should see policies for:
     - Public read access
     - Admin upload access
     - Admin update access
     - Admin delete access

## Step 3: Test the App

1. **Restart your Flutter app** (hot restart may not be enough)
2. **Try uploading a banner image:**
   - Go to Admin → Manage Banners
   - Add/edit a banner
   - Upload an image
   - The image should upload successfully

3. **Try uploading a category image:**
   - Go to Admin → Manage Categories
   - Add/edit a category
   - Upload an image
   - The category should save with the image

4. **Try uploading a product image:**
   - Go to Admin → Manage Products
   - Add/edit a product
   - Upload an image
   - The product should save with the image

## What Was Fixed in Code

### 1. Storage Service (`lib/services/storage_service.dart`)
- ✅ Added better error handling
- ✅ Added file existence checks
- ✅ Improved error messages
- ✅ Fixed file extension handling

### 2. Admin Editor Screens
- ✅ Better error messages for upload failures
- ✅ More specific error messages based on error type
- ✅ Improved user feedback

### 3. Database Setup
- ✅ Created `fix_database_issues.sql` script
- ✅ Ensures `image_url` column exists
- ✅ Ensures storage bucket and policies are set up

## Troubleshooting

### If images still don't upload:

1. **Check admin status:**
   - Make sure your user has `is_admin = TRUE` in the `profiles` table
   - Run: `SELECT id, email, is_admin FROM profiles WHERE email = 'your-email@example.com';`

2. **Check storage bucket permissions:**
   - Go to Supabase → Storage → `images` bucket
   - Make sure it's **Public**
   - Check that policies allow admin uploads

3. **Check network:**
   - Make sure you have internet connection
   - Check Supabase project status

4. **Check file size:**
   - Supabase has file size limits
   - Try a smaller image (under 5MB recommended)

### If category still shows "image_url column not found":

1. Make sure you ran the `fix_database_issues.sql` script
2. Check if the column exists:
   ```sql
   SELECT column_name FROM information_schema.columns 
   WHERE table_name = 'categories' AND column_name = 'image_url';
   ```
3. If it doesn't exist, run this manually:
   ```sql
   ALTER TABLE categories ADD COLUMN image_url TEXT;
   ```

## Next Steps

After fixing the database:
1. Restart your Flutter app
2. Try uploading images again
3. Check the home screen to see if images display correctly

If you still encounter issues, check the error messages in the app - they should now be more descriptive and help identify the problem.



























