# Clothery - Clothing Store App

A Flutter mobile application for a clothing store with authentication, user profiles, and onboarding flow.

## Features

- **Splash Screen**: App logo and initial loading screen
- **Onboarding**: Interactive slideshow with multiple images
- **Authentication**: Sign in and sign up with email/password
- **Profile Completion**: Complete user profile with name, email, gender, phone, and profile picture
- **Dark Theme**: Modern dark mode UI design
- **State Management**: Riverpod for state management
- **Backend**: Supabase for authentication and data storage

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (3.10.0 or higher)
- Dart SDK
- Supabase account (free tier available)

### 2. Supabase Setup

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to Project Settings > API
3. Copy your Project URL and anon/public key
4. Update `lib/config/supabase_config.dart` with your credentials:

**IMPORTANT: Disable Email Confirmation for Development**

To avoid email confirmation issues during development:
1. Go to **Authentication > Settings** in your Supabase dashboard
2. Find **"Enable email confirmations"**
3. **Toggle it OFF** (disable it)
4. Save changes

This allows users to sign up and be immediately authenticated. See `SUPABASE_EMAIL_SETUP.md` for more details.

```dart
class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

### 3. Database Setup

Run the following SQL in your Supabase SQL Editor to create the profiles table:

```sql
-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  gender TEXT,
  phone TEXT,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Create policy to allow users to read their own profile
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

-- Create policy to allow users to update their own profile
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Create policy to allow users to insert their own profile
CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Create storage bucket for avatars
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- Create storage policy for avatars
CREATE POLICY "Avatar images are publicly accessible"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'avatars');

CREATE POLICY "Users can upload their own avatar"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can update their own avatar"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can delete their own avatar"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── config/
│   └── supabase_config.dart      # Supabase configuration
├── providers/
│   ├── auth_provider.dart         # Authentication providers
│   └── onboarding_provider.dart  # Onboarding state management
├── router/
│   └── app_router.dart            # App routing configuration
├── screens/
│   ├── splash_screen.dart         # Splash screen
│   ├── onboarding_screen.dart    # Onboarding slideshow
│   ├── signin_screen.dart         # Sign in page
│   ├── signup_screen.dart         # Sign up page
│   ├── complete_profile_screen.dart # Profile completion
│   └── home_screen.dart           # Home screen
├── services/
│   ├── supabase_service.dart     # Supabase initialization
│   └── auth_service.dart         # Authentication service
└── main.dart                      # App entry point
```

## Images Used

- `images/hand.jpg` - App logo and splash screen
- `images/1.jpg` - Onboarding slide 1
- `images/2.jpg` - Onboarding slide 2
- `images/3.jpg` - Onboarding slide 3
- `images/work.jpeg` - Onboarding slide 4

## Technologies Used

- **Flutter**: UI framework
- **Riverpod**: State management
- **Supabase**: Backend and authentication
- **GoRouter**: Navigation
- **Image Picker**: Profile picture selection
- **Intl Phone Field**: Phone number input
- **Smooth Page Indicator**: Onboarding indicators

## Notes

- Make sure to configure your Supabase project before running the app
- The app uses dark theme throughout
- Social login buttons (Google, Apple, Facebook) are UI placeholders and need backend implementation
- Profile picture upload requires proper Supabase storage bucket configuration
