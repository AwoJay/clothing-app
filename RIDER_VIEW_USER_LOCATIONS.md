# How Riders See User Locations - Complete Guide

## Overview

As a **rider**, you can see all users who have shared their location with you in real-time on the map. This helps you know where deliveries need to be made.

## Step-by-Step Guide for Riders

### Step 1: Make Sure You're a Rider

First, you need to be marked as a rider in the database. Run this SQL in Supabase:

```sql
-- Replace 'your-email@example.com' with your actual email
UPDATE profiles 
SET user_role = 'rider' 
WHERE id = (
  SELECT id FROM auth.users 
  WHERE email = 'your-email@example.com'
);
```

### Step 2: Open the Delivery Address Screen

1. Go to **Profile** → **My Delivery Address**
2. The screen title will show **"Rider Location"** (instead of "Delivery Address")
3. You'll see a **"Start Tracking"** button at the bottom

### Step 3: Start Your Location Tracking

1. Tap **"Start Tracking"** button
2. Grant location permissions if prompted
3. Your location will now be shared with users
4. The button will turn red and say **"Stop Tracking"**

### Step 4: See User Locations on the Map

Once you're tracking, you'll see:

#### **User Location Markers (Light Blue/Azure)**
- All users who have shared their location appear as **light blue markers**
- Each marker shows a user's delivery location
- Tap a marker to center the map on that user's location

#### **User Count Badge**
- In the top-right corner, you'll see a green badge with a number
- This shows how many users are currently sharing their location
- Example: "👥 3" means 3 users are sharing

#### **Real-Time Updates**
- User locations update automatically as users move or change their location
- No need to refresh - updates happen instantly via Supabase Realtime

## Visual Guide

### Map Markers:
- **🔵 Light Blue Markers** = User locations (customers who shared their location)
- **🔴 Red Markers** = Other active riders
- **🟢 Green Marker** = Your own location (when tracking)

### Map Features:
- **Blue Lines** = Movement paths of riders
- **Tap any marker** = Center map on that location
- **Zoom controls** = Right side of map (+ and - buttons)
- **My Location button** = Right side (target icon) - centers on your location

## How It Works

### For Users (Customers):
1. User opens "Delivery Address" screen
2. User taps **"Share My Location with Riders"**
3. Their location is saved and shared with all riders
4. Location updates in real-time if they change it

### For Riders:
1. Rider opens "Delivery Address" screen (shows as "Rider Location")
2. Rider taps **"Start Tracking"** to share their location
3. Rider sees all users who have shared their location
4. User locations appear as light blue markers on the map
5. Rider can tap any user marker to navigate to that location

## Real-Time Features

### Automatic Updates:
- ✅ User locations appear instantly when shared
- ✅ User locations disappear when they stop sharing
- ✅ Location updates happen in real-time (no refresh needed)
- ✅ User count badge updates automatically

### What You'll See:
- **All active users** who have shared their location
- **Their exact coordinates** on the map
- **Real-time updates** as they change location
- **User count** in the top-right corner

## Troubleshooting

### "I don't see any user locations"
1. **Check if users have shared**: Users must tap "Share My Location with Riders"
2. **Check your role**: Make sure you're marked as 'rider' in the database
3. **Check database**: Run the SQL setup script if you haven't
4. **Wait a moment**: Real-time updates may take a few seconds

### "The user count badge shows 0"
- This means no users are currently sharing their location
- Ask users to tap "Share My Location with Riders" button

### "I can't see the map"
- Make sure Google Maps API key is configured
- Check internet connection
- Try restarting the app

## Tips for Riders

1. **Keep tracking active** while making deliveries so users can see you
2. **Check user locations** before starting a delivery route
3. **Tap user markers** to get directions to their location
4. **Watch the user count** to see how many deliveries are pending
5. **Use zoom controls** to see the full area or focus on specific locations

## Database Setup

Make sure you've run the complete database setup:

1. Go to Supabase SQL Editor
2. Run `rider_location_database_setup.sql`
3. This creates:
   - `user_locations` table (for users to share location)
   - `rider_locations` table (for rider tracking)
   - Real-time subscriptions

## Summary

**As a Rider:**
- ✅ See all users who shared their location (light blue markers)
- ✅ See user count in top-right corner
- ✅ Real-time updates as users change location
- ✅ Tap markers to navigate to user locations
- ✅ Start/Stop your own tracking

**The map shows:**
- Your location (green marker when tracking)
- User locations (light blue markers)
- Other riders (red markers)
- Movement paths (blue lines)

Everything updates in real-time automatically!

