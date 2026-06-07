# Fix Google Maps Plugin Registration Error

## Error
```
PlatformException: Trying to create a platform view of unregistered type: plugins.flutter.dev/google_maps_android
```

## Solution

This error occurs when the Google Maps plugin isn't properly registered. Follow these steps:

### Step 1: Clean and Rebuild (REQUIRED)

The app must be completely rebuilt after adding the Google Maps dependency:

```bash
cd cloth_store
flutter clean
flutter pub get
flutter run
```

**Important:** Do NOT use hot reload (r) or hot restart (R). You must do a full rebuild.

### Step 2: Verify Configuration

1. **Check minSdk**: The `build.gradle.kts` has been updated to set `minSdk = 20` (required for Google Maps)

2. **Check AndroidManifest**: Ensure the Google Maps API key is set:
   - Open `android/app/src/main/AndroidManifest.xml`
   - Replace `YOUR_GOOGLE_MAPS_API_KEY` with your actual API key
   - See `GOOGLE_MAPS_SETUP.md` for instructions on getting an API key

### Step 3: If Error Persists

If you still get the error after a full rebuild:

1. **Stop the app completely** (not just pause)
2. **Uninstall the app** from your device/emulator
3. **Run again**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

### Step 4: Verify Plugin Registration

The Google Maps plugin should auto-register. If issues persist:

1. Check that `google_maps_flutter: ^2.5.0` is in `pubspec.yaml`
2. Verify `flutter pub get` completed successfully
3. Ensure you're using a physical device or emulator with Google Play Services

### Common Issues

- **Hot reload won't work**: You must do a full rebuild after adding native plugins
- **Emulator without Google Play**: Use an emulator with Google Play Services, or test on a physical device
- **API Key not set**: The map will show an error, but the plugin should still register

### Testing

After rebuilding, the map should appear. If you see a blank screen with an error message about the API key, that's actually progress - it means the plugin is registered and working, you just need to add your API key.
























