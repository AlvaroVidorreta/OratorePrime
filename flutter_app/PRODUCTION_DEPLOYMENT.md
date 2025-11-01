# Production Deployment Guide

This guide covers the complete process for deploying Oratore to production, including Firebase setup, API key configuration, and app store submission.

## Prerequisites

- Flutter SDK 3.10.0 or higher
- Android Studio with Android SDK
- Xcode (for iOS builds)
- Firebase project created
- Google Gemini AI API key
- Apple Developer account (for iOS)
- Google Play Console account (for Android)

## Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Enter project name: `oratore-production`
4. Enable Google Analytics (recommended)
5. Complete project creation

### 1.2 Enable Firebase Services

1. **Crashlytics**: Go to Crashlytics → Get started → Follow setup instructions
2. **Analytics**: Should be enabled by default if selected during project creation
3. **Performance Monitoring**: Go to Performance → Get started

### 1.3 Add Apps to Firebase Project

#### Android App
1. Click "Add app" → Android
2. Package name: `com.oratore.app`
3. App nickname: `Oratore Android`
4. Download `google-services.json`
5. Place file at `android/app/google-services.json`

#### iOS App
1. Click "Add app" → iOS
2. Bundle ID: `com.oratore.app`
3. App nickname: `Oratore iOS`
4. Download `GoogleService-Info.plist`
5. Place file at `ios/Runner/GoogleService-Info.plist`

## Step 2: API Key Configuration

### 2.1 Get Gemini AI API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Create new API key
3. Copy the API key (starts with `AIza...`)

### 2.2 Configure Production Keys

Run the configuration script:

```bash
cd flutter_app
dart scripts/configure_production.dart
```

Or manually update `lib/core/config/app_config.dart`:
- Replace `AIzaSyDummyGeminiKeyForProductionReplaceMeWithRealKey` with your actual API key

### 2.3 Test API Connectivity

```bash
dart scripts/test_api_connectivity.dart
```

This will verify:
- Gemini API key is valid and working
- Firebase configuration is correct
- Network connectivity is available

## Step 3: Generate Signing Keys and Certificates

### 3.1 Android Signing

1. Generate keystore:
```bash
keytool -genkey -v -keystore android/app/keystore/release.keystore -alias release -keyalg RSA -keysize 2048 -validity 10000
```

2. Create `android/key.properties`:
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=release
storeFile=keystore/release.keystore
```

3. Update `android/app/build.gradle` signing configuration (already configured)

### 3.2 iOS Signing

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target → Signing & Capabilities
3. Select your development team
4. Ensure bundle identifier is `com.oratore.app`
5. Create distribution certificate and provisioning profile in Apple Developer portal

## Step 4: Build Production Releases

### 4.1 Android Build

```bash
# Build AAB (recommended for Play Store)
flutter build appbundle --release

# Or build APK
flutter build apk --release
```

Output files:
- AAB: `build/app/outputs/bundle/release/app-release.aab`
- APK: `build/app/outputs/flutter-apk/app-release.apk`

### 4.2 iOS Build

```bash
# Build for iOS
flutter build ios --release

# Create IPA using Xcode
# 1. Open ios/Runner.xcworkspace in Xcode
# 2. Product → Archive
# 3. Distribute App → App Store Connect
```

### 4.3 Test Production Builds

1. Install on physical devices
2. Test all core features:
   - Audio recording
   - AI analysis
   - Session storage
   - Firebase analytics/crashlytics
3. Verify performance and stability

## Step 5: App Store Submission

### 5.1 Google Play Store

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app:
   - App name: `Oratore`
   - Default language: Spanish
   - App or game: App
   - Free or paid: Free

3. Complete store listing:
   - Short description (80 chars)
   - Full description (4000 chars)
   - Screenshots (phone, tablet)
   - Feature graphic
   - App icon

4. Upload AAB file:
   - Go to Release → Production
   - Create new release
   - Upload `app-release.aab`
   - Add release notes

5. Complete content rating questionnaire
6. Set up pricing and distribution
7. Submit for review

### 5.2 Apple App Store

1. Go to [App Store Connect](https://appstoreconnect.apple.com/)
2. Create new app:
   - Platform: iOS
   - Name: `Oratore`
   - Bundle ID: `com.oratore.app`
   - SKU: `oratore-ios`
   - Language: Spanish

3. Complete app information:
   - Description
   - Keywords
   - Screenshots (iPhone, iPad)
   - App icon

4. Upload build using Xcode or Transporter
5. Submit for App Review

## Step 6: Monitoring and Maintenance

### 6.1 Firebase Monitoring

- **Crashlytics**: Monitor crash reports and fix critical issues
- **Analytics**: Track user engagement and feature usage
- **Performance**: Monitor app startup time and network requests

### 6.2 App Store Monitoring

- Monitor reviews and ratings
- Respond to user feedback
- Track download and usage metrics

### 6.3 Updates and Maintenance

1. Regular dependency updates
2. Security patches
3. Feature improvements based on user feedback
4. Performance optimizations

## Environment Variables for CI/CD

For automated builds, set these environment variables:

```bash
# Required
GEMINI_API_KEY=your_actual_gemini_api_key

# Optional (for CI/CD)
GOOGLE_SERVICES_JSON=base64_encoded_google_services_json
GOOGLE_SERVICE_INFO_PLIST=base64_encoded_plist_content
ANDROID_KEYSTORE_PASSWORD=your_keystore_password
ANDROID_KEY_PASSWORD=your_key_password
```

## Troubleshooting

### Common Issues

1. **Build failures**: Check Flutter doctor and dependency versions
2. **Signing issues**: Verify certificates and provisioning profiles
3. **API connectivity**: Test with connectivity script
4. **Firebase issues**: Check configuration files and project settings

### Support

- Check Firebase Console for error logs
- Use Flutter doctor for build environment issues
- Review app store rejection reasons carefully
- Monitor Crashlytics for runtime issues

## Security Checklist

- [ ] API keys are not hardcoded in source code
- [ ] Firebase security rules are properly configured
- [ ] App signing certificates are secure
- [ ] User data is encrypted at rest
- [ ] Network communications use HTTPS
- [ ] Sensitive logs are disabled in production

## Performance Checklist

- [ ] App startup time < 3 seconds
- [ ] Audio recording latency < 100ms
- [ ] API response times < 5 seconds
- [ ] Memory usage < 200MB
- [ ] Battery usage optimized
- [ ] Offline functionality works properly