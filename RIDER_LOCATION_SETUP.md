# Rider Location Tracking & Delivery Address Setup

This document explains how to set up and use the rider location tracking and delivery address features.

## Overview

The app now supports:
- **Users** can set their delivery address by selecting a location on the map
- **Riders** can start location tracking to share their real-time location
- **Real-time tracking** - Users can see active riders moving on the map in real-time
- **Location updates** - Rider movements are tracked and displayed with polylines showing their path

## Setup Steps

### 1. Install Dependencies

Run the following command to install the new packages:

```bash
flutter pub get
```

### 2. Set Up Google Maps API Key

Follow the instructions in `GOOGLE_MAPS_SETUP.md` to:
- Get a Google Maps API key
- Configure it for Android (and iOS if needed)

### 3. Run Database Setup

1. Go to your Supabase Dashboard → SQL Editor
2. Run the SQL script from `rider_location_database_setup.sql`
3. This will create:
   - `user_role` column in profiles table
   - `delivery_addresses` table
   - `rider_locations` table
   - Real-time subscriptions for rider locations

### 4. Make a User a Rider

To make a user a rider, run this SQL in Supabase:

```sql
-- Replace 'user-email@example.com' with the actual email
UPDATE profiles 
SET user_role = 'rider' 
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'user-email@example.com'
);
```

Or you can make an admin a rider (admins can also track):

```sql
UPDATE profiles 
SET user_role = 'admin' 
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'admin-email@example.com'
);
```

## How to Use

### For Users (Setting Delivery Address)

1. Go to **Profile** → **My Delivery Address**
2. The map will show your current location (if permissions granted)
3. Tap anywhere on the map to select a delivery address
4. A blue marker will appear at the selected location
5. Tap **"Save Delivery Address"** to save

### For Riders (Location Tracking)

1. Go to **Profile** → **My Delivery Address** (or **Rider Location** if you're a rider)
2. Tap **"Start Tracking"** button
3. Grant location permissions if prompted
4. Your location will be shared in real-time with users
5. Tap **"Stop Tracking"** when done

### For Users (Viewing Riders)

1. Go to **Profile** → **My Delivery Address**
2. Active riders will appear as red markers on the map
3. Tap on a rider marker to follow their movement
4. The map will show polylines indicating the rider's path
5. The map will automatically follow the selected rider as they move

## Features

### Real-time Updates
- Rider locations update automatically using Supabase Realtime
- No need to refresh - changes appear instantly
- Polylines show the rider's movement path

### Location Tracking
- High accuracy GPS tracking
- Updates every 10 meters of movement
- Tracks heading, speed, and accuracy

### Map Controls
- **My Location** button - Centers map on your location
- **Zoom In/Out** buttons - Control map zoom level
- **Tap to select** - Tap anywhere to set delivery address

## Database Tables

### `delivery_addresses`
Stores user delivery addresses with:
- Address details (line1, line2, city, state, postal code, country)
- Latitude and longitude coordinates
- Default address flag

### `rider_locations`
Stores real-time rider locations with:
- Rider ID
- Current latitude and longitude
- Heading (direction in degrees)
- Speed (in m/s)
- Accuracy (in meters)
- Active status

### `profiles` (updated)
Added `user_role` column:
- `'user'` - Regular user (default)
- `'rider'` - Delivery rider
- `'admin'` - Admin (can also track)

## Security

- Row Level Security (RLS) is enabled on all tables
- Users can only view/update their own delivery addresses
- Riders can only update their own location
- Users can view all active rider locations (for tracking deliveries)
- Riders can view their own location data

## Troubleshooting

### Map not showing
- Check Google Maps API key is configured correctly
- Verify Maps SDK is enabled in Google Cloud Console
- Check API key restrictions allow your app

### Location permission denied
- The app requests permissions automatically
- Check device location services are enabled
- Verify app permissions in device settings

### Real-time updates not working
- Ensure Supabase Realtime is enabled for `rider_locations` table
- Check that the rider has started tracking (`is_active = true`)
- Verify network connectivity
- Check Supabase Realtime logs in dashboard

### Rider not appearing on map
- Verify rider has started tracking
- Check `is_active = true` in database
- Ensure rider's `user_role` is set to 'rider' or 'admin'

## Next Steps

Consider adding:
- Reverse geocoding to get actual addresses from coordinates
- Address search/autocomplete
- Multiple delivery addresses management
- Order assignment to riders
- Estimated delivery time calculation
- Push notifications for location updates
























