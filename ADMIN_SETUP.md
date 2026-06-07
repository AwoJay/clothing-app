# Admin System Setup Guide

## Overview
The admin system allows authorized users to manage the home page content including banners, products, and categories.

## Setup Steps

### 1. Run Database Setup
Run the SQL script in `admin_database_setup.sql` in your Supabase SQL Editor. This will create:
- `is_admin` column in profiles table
- `home_banners` table
- `categories` table
- `products` table
- Row Level Security policies

### 2. Make Yourself an Admin
After creating your account and completing your profile, run this SQL in Supabase SQL Editor:

```sql
-- Replace 'your-email@example.com' with your actual email
UPDATE profiles 
SET is_admin = TRUE 
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'your-email@example.com'
);
```

### 3. Access Admin Panel
1. Sign in to the app with your admin account
2. Click "Admin Login" link at the bottom of the sign-in screen
3. Or navigate directly to `/admin/login` route
4. After successful login, you'll be redirected to the admin dashboard

## Admin Features

### Admin Dashboard (`/admin/dashboard`)
- Overview of admin controls
- Quick access to all management screens
- View home page preview

### Manage Banners (`/admin/banners`)
- Add promotional banners
- Edit banner content (title, subtitle, discount, button text)
- Delete banners
- Banners appear in the home page carousel

### Manage Categories (`/admin/categories`)
- Add product categories
- Edit category names
- Delete categories
- Categories appear as tabs on the home page

### Manage Products (`/admin/products`)
- Add products with:
  - Name
  - Category
  - Description
  - Price
  - Original price (for discounts)
  - Image URL (optional)
- Edit existing products
- Delete products
- Products appear in the "Most Popular" section

## Home Page Display

The home screen automatically fetches and displays:
- Active banners in a carousel
- Category tabs (All + your categories)
- Products filtered by selected category
- All content is managed through the admin panel

## Security

- Only users with `is_admin = TRUE` in the profiles table can access admin features
- Row Level Security (RLS) policies ensure only admins can modify content
- Regular users can only view active content

## Troubleshooting

**Can't access admin panel?**
- Verify your account has `is_admin = TRUE` in the profiles table
- Make sure you're signed in with the correct account
- Check that the database setup SQL was run successfully

**Content not showing on home page?**
- Ensure items have `is_active = TRUE`
- Check that the database tables exist
- Verify RLS policies are set up correctly

**Getting permission errors?**
- Run the database setup SQL again
- Check that your user ID matches in both auth.users and profiles tables



























