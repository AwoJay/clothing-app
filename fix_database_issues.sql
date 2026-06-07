-- Fix Database Issues
-- Run this script in Supabase SQL Editor to fix missing columns and storage issues

-- ============================================
-- STEP 1: Add image_url column to categories if it doesn't exist
-- ============================================
ALTER TABLE categories 
ADD COLUMN IF NOT EXISTS image_url TEXT;

-- ============================================
-- STEP 2: Ensure images storage bucket exists
-- ============================================
INSERT INTO storage.buckets (id, name, public)
VALUES ('images', 'images', true)
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- STEP 3: Create/Update storage policies for images bucket
-- ============================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Images are publicly accessible" ON storage.objects;
DROP POLICY IF EXISTS "Admins can upload images" ON storage.objects;
DROP POLICY IF EXISTS "Admins can update images" ON storage.objects;
DROP POLICY IF EXISTS "Admins can delete images" ON storage.objects;

-- Public read for images
CREATE POLICY "Images are publicly accessible"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'images');

-- Admins can upload images
CREATE POLICY "Admins can upload images"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'images' AND
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.is_admin = TRUE
    )
  );

-- Admins can update images
CREATE POLICY "Admins can update images"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'images' AND
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.is_admin = TRUE
    )
  );

-- Admins can delete images
CREATE POLICY "Admins can delete images"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'images' AND
    EXISTS (
      SELECT 1 FROM profiles
      WHERE profiles.id = auth.uid()
      AND profiles.is_admin = TRUE
    )
  );

-- ============================================
-- STEP 4: Verify the column was added
-- ============================================
-- This query will show you the categories table structure
-- You should see image_url in the result
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'categories';

