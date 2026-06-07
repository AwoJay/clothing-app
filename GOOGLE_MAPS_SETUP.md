# Google Maps Setup Guide

This guide will help you set up Google Maps for the delivery address and rider tracking features.

## Step 1: Get a Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (if building for iOS)
4. Go to **Credentials** → **Create Credentials** → **API Key**
5. Copy your API key

## Step 2: Configure Android

1. Open `android/app/src/main/AndroidManifest.xml`
2. Find the line with `YOUR_GOOGLE_MAPS_API_KEY`
3. Replace it with your actual API key:

```xml
<meta-data
  android:name="com.google.android.geo.API_KEY"
  android:value="YOUR_ACTUAL_API_KEY_HERE"/>
```

## Step 3: Configure iOS (if building for iOS)

1. Open `ios/Runner/AppDelegate.swift`
2. Add the following import at the top:

```swift
import GoogleMaps
```

3. In the `application(_:didFinishLaunchingWithOptions:)` method, add:

```swift
GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
```

4. Open `ios/Runner/Info.plist`
5. Add your API key:

```xml
<key>GMSApiKey</key>
<string>YOUR_ACTUAL_API_KEY_HERE</string>
```

## Step 4: Restrict Your API Key (Recommended for Production)

1. In Google Cloud Console, go to **Credentials**
2. Click on your API key
3. Under **Application restrictions**, select:
   - **Android apps** (add your package name and SHA-1 certificate fingerprint)
   - **iOS apps** (add your bundle identifier)
4. Under **API restrictions**, restrict to:
   - Maps SDK for Android
   - Maps SDK for iOS

## Step 5: Install Dependencies

Run the following command to install the new dependencies:

```bash
flutter pub get
```

## Step 6: Run Database Setup

Run the SQL script in `rider_location_database_setup.sql` in your Supabase SQL Editor to create the necessary tables.

## Features

Once set up, the app will support:

- **Users**: Can set their delivery address by selecting a location on the map
- **Riders**: Can start location tracking to share their real-time location
- **Real-time Tracking**: Users can see active riders moving on the map in real-time
- **Location Updates**: Rider movements are tracked and displayed with polylines showing their path

## Troubleshooting

### Map not showing
- Verify your API key is correct
- Check that Maps SDK for Android/iOS is enabled
- Ensure API key restrictions allow your app

### Location permission denied
- The app will request location permissions automatically
- Make sure location services are enabled on the device
- Check app permissions in device settings

### Real-time updates not working
- Ensure Supabase Realtime is enabled for the `rider_locations` table
- Check that the rider has started tracking
- Verify network connectivity

