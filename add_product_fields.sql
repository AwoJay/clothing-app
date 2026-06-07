-- Add gender and rating fields to products table
-- Run this script in your Supabase SQL Editor

-- Add gender column (nullable)
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS gender TEXT;

-- Add rating column (nullable, 0-5 scale)
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS rating DECIMAL(3, 2) CHECK (rating >= 0 AND rating <= 5);

-- Add comment for documentation
COMMENT ON COLUMN products.gender IS 'Product gender: Male, Female, or NULL (Not Defined)';
COMMENT ON COLUMN products.rating IS 'Product rating: 0.00 to 5.00';


























