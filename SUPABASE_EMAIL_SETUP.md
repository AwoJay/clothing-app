# Supabase Email Confirmation Setup

## Problem
When signing up, email confirmation links redirect to `localhost:3000` which doesn't work on mobile devices.

## Solution Options

### Option 1: Disable Email Confirmation (Recommended for Development)

1. Go to your Supabase project dashboard
2. Navigate to **Authentication > Settings**
3. Find **"Enable email confirmations"**
4. **Toggle it OFF** (disable it)
5. Save changes

This allows users to sign up and be immediately authenticated without email confirmation.

### Option 2: Configure Redirect URLs (For Production)

1. Go to your Supabase project dashboard
2. Navigate to **Authentication > URL Configuration**
3. Add your redirect URLs:
   - **Site URL**: `clothstore://auth/callback` (for mobile deep linking)
   - **Redirect URLs**: Add `clothstore://auth/callback`
4. Save changes

### Option 3: Use a Custom Domain (For Production)

If you have a custom domain, you can:
1. Set up a web page that handles the confirmation
2. Configure that URL in Supabase
3. The web page can then redirect to your mobile app using deep linking

## Current Implementation

The app is configured to use `clothstore://auth/callback` as the redirect URL. For this to work:

1. **For Development**: Disable email confirmation (Option 1)
2. **For Production**: Set up deep linking properly in your Flutter app

## Deep Linking Setup (Advanced)

To enable deep linking in Flutter:

1. **Android**: Update `android/app/src/main/AndroidManifest.xml`
2. **iOS**: Update `ios/Runner/Info.plist`

But for now, **Option 1 (Disable Email Confirmation)** is the easiest solution for development.



























