# Fix Google Maps API Key Authorization Error

## Error Message
```
Authorization failure. Ensure that the "Google Maps Android API v2" is enabled.
Ensure that the following Android Key exists:
  API Key: AIzaSyDhlYgz8Inrm0_TBVbEy28knsAgHhNkZcg 
  Android Application: 42:17:37:E0:25:20:82:3F:38:E1:1A:63:75:EF:30:DA:36:D4:EA:B0;com.example.cloth_store
```

## Solution Steps

### Step 1: Go to Google Cloud Console

1. Open [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project (or create one if you don't have one)

### Step 2: Enable Google Maps Android API v2

1. Go to **APIs & Services** → **Library** (or search for "APIs & Services")
2. Search for **"Maps SDK for Android"**
3. Click on it and click **Enable**
4. **Important:** Make sure it's "Maps SDK for Android" (not "Maps JavaScript API")

### Step 3: Configure Your API Key

1. Go to **APIs & Services** → **Credentials**
2. Find your API key: `AIzaSyDhlYgz8Inrm0_TBVbEy28knsAgHhNkZcg`
3. Click on the API key to edit it

### Step 4: Set Application Restrictions

1. Under **Application restrictions**, select **Android apps**
2. Click **Add an item**
3. Enter the following:
   - **Package name:** `com.example.cloth_store`
   - **SHA-1 certificate fingerprint:** `42:17:37:E0:25:20:82:3F:38:E1:1A:63:75:EF:30:DA:36:D4:EA:B0`
4. Click **Save**

### Step 5: Set API Restrictions (Optional but Recommended)

1. Under **API restrictions**, select **Restrict key**
2. Check **Maps SDK for Android**
3. Click **Save**

### Step 6: Get Your SHA-1 Fingerprint (If Different)

If you need to get your SHA-1 fingerprint manually:

**For Debug Build:**
```bash
cd cloth_store/android
./gradlew signingReport
```

Or on Windows:
```bash
cd cloth_store/android
gradlew signingReport
```

Look for the SHA1 value under `Variant: debug`

**Alternative method:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

### Step 7: Rebuild the App

After configuring the API key:

1. Stop the app completely
2. Rebuild:
   ```bash
   cd cloth_store
   flutter clean
   flutter run
   ```

## Quick Checklist

- [ ] Maps SDK for Android is enabled in Google Cloud Console
- [ ] API key has Android app restriction set
- [ ] Package name matches: `com.example.cloth_store`
- [ ] SHA-1 fingerprint matches: `42:17:37:E0:25:20:82:3F:38:E1:1A:63:75:EF:30:DA:36:D4:EA:B0`
- [ ] API restrictions allow "Maps SDK for Android"
- [ ] App has been rebuilt after changes

## Common Issues

### "API key not valid"
- Make sure Maps SDK for Android is enabled (not just Maps JavaScript API)
- Check that the API key restrictions allow your app

### "This API key is not authorized"
- Verify the SHA-1 fingerprint matches exactly
- Make sure package name is correct: `com.example.cloth_store`
- Wait a few minutes after saving changes (Google may take time to propagate)

### Map still blank after fixing
- Do a full rebuild (not hot reload)
- Check that you enabled "Maps SDK for Android" not "Maps JavaScript API"
- Verify the API key in AndroidManifest.xml matches the one in Google Cloud Console

## Need Help?

If you're still having issues:
1. Double-check the SHA-1 fingerprint matches
2. Ensure Maps SDK for Android (not JavaScript API) is enabled
3. Wait 5-10 minutes after making changes in Google Cloud Console
4. Try creating a new API key if the current one doesn't work
























