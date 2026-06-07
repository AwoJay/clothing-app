-- Rider Location and Delivery Address Database Setup
-- Run this script in your Supabase SQL Editor

-- ============================================
-- STEP 1: Add user role column to profiles table
-- ============================================
-- Add role column if it doesn't exist (user, rider, admin)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS user_role TEXT DEFAULT 'user' CHECK (user_role IN ('user', 'rider', 'admin'));

-- Update existing admins to have admin role
UPDATE profiles 
SET user_role = 'admin' 
WHERE is_admin = TRUE AND user_role = 'user';

-- ============================================
-- STEP 2: Create delivery_addresses table
-- ============================================
CREATE TABLE IF NOT EXISTS delivery_addresses (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  address_line1 TEXT NOT NULL,
  address_line2 TEXT,
  city TEXT NOT NULL,
  state TEXT,
  postal_code TEXT,
  country TEXT DEFAULT 'Rwanda',
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  is_default BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- STEP 3: Create user_locations table for users to share their location
-- ============================================
CREATE TABLE IF NOT EXISTS user_locations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  is_shared BOOLEAN DEFAULT TRUE, -- Whether user wants to share location with riders
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id) -- One location record per user
);

-- ============================================
-- STEP 4: Create rider_locations table for real-time tracking
-- ============================================
CREATE TABLE IF NOT EXISTS rider_locations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  rider_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  heading DOUBLE PRECISION, -- Direction in degrees (0-360)
  speed DOUBLE PRECISION, -- Speed in m/s
  accuracy DOUBLE PRECISION, -- Location accuracy in meters
  is_active BOOLEAN DEFAULT TRUE, -- Whether rider is currently active/delivering
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(rider_id) -- One location record per rider
);

-- ============================================
-- STEP 4: Enable Row Level Security
-- ============================================
ALTER TABLE delivery_addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE rider_locations ENABLE ROW LEVEL SECURITY;

-- ============================================
-- STEP 5: Create RLS Policies for delivery_addresses
-- ============================================
-- Users can view their own delivery addresses
DROP POLICY IF EXISTS "Users can view own delivery addresses" ON delivery_addresses;
CREATE POLICY "Users can view own delivery addresses"
  ON delivery_addresses FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own delivery addresses
DROP POLICY IF EXISTS "Users can insert own delivery addresses" ON delivery_addresses;
CREATE POLICY "Users can insert own delivery addresses"
  ON delivery_addresses FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own delivery addresses
DROP POLICY IF EXISTS "Users can update own delivery addresses" ON delivery_addresses;
CREATE POLICY "Users can update own delivery addresses"
  ON delivery_addresses FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own delivery addresses
DROP POLICY IF EXISTS "Users can delete own delivery addresses" ON delivery_addresses;
CREATE POLICY "Users can delete own delivery addresses"
  ON delivery_addresses FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- STEP 6: Create RLS Policies for user_locations
-- ============================================
-- Users can view and update their own location
DROP POLICY IF EXISTS "Users can view own location" ON user_locations;
CREATE POLICY "Users can view own location"
  ON user_locations FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own location
DROP POLICY IF EXISTS "Users can insert own location" ON user_locations;
CREATE POLICY "Users can insert own location"
  ON user_locations FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own location
DROP POLICY IF EXISTS "Users can update own location" ON user_locations;
CREATE POLICY "Users can update own location"
  ON user_locations FOR UPDATE
  USING (auth.uid() = user_id);

-- Riders can view all shared user locations
DROP POLICY IF EXISTS "Riders can view shared user locations" ON user_locations;
CREATE POLICY "Riders can view shared user locations"
  ON user_locations FOR SELECT
  USING (is_shared = TRUE);

-- ============================================
-- STEP 7: Create RLS Policies for rider_locations
-- ============================================
-- Riders can view and update their own location
DROP POLICY IF EXISTS "Riders can view own location" ON rider_locations;
CREATE POLICY "Riders can view own location"
  ON rider_locations FOR SELECT
  USING (auth.uid() = rider_id);

-- Riders can insert their own location
DROP POLICY IF EXISTS "Riders can insert own location" ON rider_locations;
CREATE POLICY "Riders can insert own location"
  ON rider_locations FOR INSERT
  WITH CHECK (auth.uid() = rider_id);

-- Riders can update their own location
DROP POLICY IF EXISTS "Riders can update own location" ON rider_locations;
CREATE POLICY "Riders can update own location"
  ON rider_locations FOR UPDATE
  USING (auth.uid() = rider_id);

-- Users can view all active rider locations (for tracking deliveries)
DROP POLICY IF EXISTS "Users can view active rider locations" ON rider_locations;
CREATE POLICY "Users can view active rider locations"
  ON rider_locations FOR SELECT
  USING (is_active = TRUE);

-- ============================================
-- STEP 8: Create function to update updated_at timestamp
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
DROP TRIGGER IF EXISTS update_delivery_addresses_updated_at ON delivery_addresses;
CREATE TRIGGER update_delivery_addresses_updated_at
  BEFORE UPDATE ON delivery_addresses
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_user_locations_updated_at ON user_locations;
CREATE TRIGGER update_user_locations_updated_at
  BEFORE UPDATE ON user_locations
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_rider_locations_updated_at ON rider_locations;
CREATE TRIGGER update_rider_locations_updated_at
  BEFORE UPDATE ON rider_locations
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- STEP 9: Create indexes for better performance
-- ============================================
CREATE INDEX IF NOT EXISTS idx_delivery_addresses_user_id ON delivery_addresses(user_id);
CREATE INDEX IF NOT EXISTS idx_delivery_addresses_default ON delivery_addresses(user_id, is_default) WHERE is_default = TRUE;
CREATE INDEX IF NOT EXISTS idx_user_locations_user_id ON user_locations(user_id);
CREATE INDEX IF NOT EXISTS idx_user_locations_shared ON user_locations(is_shared) WHERE is_shared = TRUE;
CREATE INDEX IF NOT EXISTS idx_rider_locations_rider_id ON rider_locations(rider_id);
CREATE INDEX IF NOT EXISTS idx_rider_locations_active ON rider_locations(is_active) WHERE is_active = TRUE;
CREATE INDEX IF NOT EXISTS idx_profiles_user_role ON profiles(user_role);

-- ============================================
-- STEP 10: Enable Realtime for location tracking
-- ============================================
-- Enable realtime publication for location tables
-- Use DO block to avoid errors if tables are already in publication
DO $$
BEGIN
  -- Add user_locations if not already in publication
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' 
    AND tablename = 'user_locations'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE user_locations;
  END IF;
  
  -- Add rider_locations if not already in publication
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' 
    AND tablename = 'rider_locations'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE rider_locations;
  END IF;
END $$;

