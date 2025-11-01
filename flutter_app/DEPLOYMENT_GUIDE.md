# Oratore Deployment Guide

This guide covers the complete deployment process for the Oratore Flutter app to both Google Play Store and Apple App Store.

## Prerequisites

### Development Environment
- Flutter SDK 3.10.0 or higher
- Android Studio with Android SDK
- Xcode (for iOS builds, macOS only)
- Git for version control

### Accounts Required
- Google Play Console account ($25 one-time fee)
- Apple Developer Program account ($99/year)
- Firebase project for crash reporting and analytics

## Pre-Deployment Setup

### 1. Firebase Configuration

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add Android app with package name: `com.oratore.app`
3. Add iOS app with bundle ID: `com.oratore.app`
4. Download configuration files:
   - `google-services.json` for Android → `android/app/`
   - `GoogleService-Info.plist` for iOS → `ios/Runner/`

### 2. Android Signing Setup

1. Generate a signing key:
   ```bash
   keytool -genkey -v -keystore android/app/keystore/release.keystore -alias oratore-release -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Create `android/key.properties`:
   ```properties
   storePassword=YOUR_KEYSTORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=oratore-release
   storeFile=keystore/release.keystore
   ```

3. **IMPORTANT**: Never commit `key.properties` or keystore files to version control

### 3. iOS Signing Setup

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner project → Signing & Capabilities
3. Set Team to your Apple Developer account
4. Set Bundle Identifier to `com.oratore.app`
5. Enable automatic signing for development
6. For production, use distribution certificates

## Build Process

### Automated Build (Recommended)

#### Windows:
```powershell
cd flutter_app
.\scripts\build_release.ps1
```

#### macOS/Linux:
```bash
cd flutter_app
chmod +x scripts/build_release.sh
./scripts/build_release.sh
```

### Manual Build

#### Android:
```bash
# APK for direct installation
flutter build apk --release --split-per-abi

# App Bundle for Play Store (recommended)
flutter build appbundle --release
```

#### iOS:
```bash
# iOS build
flutter build ios --release

# IPA for App Store
flutter build ipa --release
```

## App Store Preparation

### Android (Google Play Store)

#### Required Assets:
1. **App Icon**: 512x512 PNG (high-res icon)
2. **Feature Graphic**: 1024x500 PNG
3. **Screenshots**: 
   - Phone: 1080x1920 (minimum), 2-8 images
   - Tablet: 1200x1920 (optional), 1-8 images

#### Store Listing:
- **Title**: Oratore - Voice Training
- **Short Description**: AI-powered voice training for better speaking skills
- **Full Description**: See `release/app_store_assets/app_description.md`
- **Category**: Education
- **Content Rating**: Everyone
- **Privacy Policy**: Required (create and host online)

#### Upload Process:
1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app
3. Upload AAB file in Production track
4. Fill in store listing details
5. Set up pricing and distribution
6. Submit for review

### iOS (Apple App Store)

#### Required Assets:
1. **App Icon**: 1024x1024 PNG (App Store icon)
2. **Screenshots**:
   - iPhone 6.7": 1290x2796 (required)
   - iPhone 6.5": 1242x2688 (required)
   - iPhone 5.5": 1242x2208 (required)
   - iPad Pro 12.9": 2048x2732 (optional)

#### Store Listing:
- **Name**: Oratore
- **Subtitle**: Voice Training & AI Feedback
- **Description**: See `release/app_store_assets/app_description.md`
- **Keywords**: voice training, public speaking, AI feedback
- **Category**: Education
- **Age Rating**: 4+

#### Upload Process:
1. Archive app in Xcode or use `flutter build ipa`
2. Upload to App Store Connect using Xcode or Transporter
3. Fill in app information in App Store Connect
4. Add screenshots and metadata
5. Submit for review

## Testing Checklist

### Pre-Release Testing
- [ ] Test on multiple Android devices (different screen sizes, OS versions)
- [ ] Test on multiple iOS devices (iPhone, iPad if supported)
- [ ] Test all practice modes and features
- [ ] Test audio recording and playback
- [ ] Test AI analysis functionality
- [ ] Test offline functionality
- [ ] Test app permissions (microphone)
- [ ] Test app lifecycle (background/foreground)
- [ ] Verify crash reporting works
- [ ] Check analytics integration

### Performance Testing
- [ ] App startup time < 3 seconds
- [ ] Audio recording latency < 100ms
- [ ] Memory usage stays reasonable during long sessions
- [ ] Battery usage is acceptable
- [ ] Network requests handle timeouts gracefully

### Security Testing
- [ ] API keys are not exposed in the app
- [ ] User data is encrypted locally
- [ ] Network communication uses HTTPS
- [ ] Permissions are requested appropriately

## Release Process

### Version Management
1. Update version in `pubspec.yaml`:
   ```yaml
   version: 1.0.0+1  # version+build_number
   ```

2. Update version codes for platforms if needed

### Release Steps
1. **Code Freeze**: Stop adding new features
2. **Testing**: Complete all testing checklists
3. **Build**: Create release builds using scripts
4. **Upload**: Submit to app stores
5. **Monitor**: Watch for crashes and user feedback

### Post-Release
1. Monitor crash reports in Firebase Crashlytics
2. Check analytics for user behavior
3. Respond to user reviews
4. Plan next release based on feedback

## Troubleshooting

### Common Android Issues
- **Build fails**: Check SDK versions and dependencies
- **Signing errors**: Verify keystore path and passwords
- **Upload rejected**: Ensure target SDK is up to date

### Common iOS Issues
- **Code signing**: Verify certificates and provisioning profiles
- **Build errors**: Check Xcode project settings
- **App Store rejection**: Review App Store guidelines

### Firebase Issues
- **Crashlytics not working**: Verify configuration files are in correct locations
- **Analytics not showing**: Check Firebase project settings and wait 24 hours for data

## Security Best Practices

1. **Never commit sensitive files**:
   - `android/key.properties`
   - `android/app/keystore/`
   - `android/app/google-services.json` (if it contains sensitive data)
   - `ios/Runner/GoogleService-Info.plist` (if it contains sensitive data)

2. **Use environment variables** for sensitive configuration in CI/CD

3. **Enable ProGuard/R8** for Android release builds (already configured)

4. **Use App Transport Security** for iOS (already configured)

## Support and Maintenance

### Monitoring
- Set up alerts for crash rates > 1%
- Monitor app store ratings and reviews
- Track key performance metrics

### Updates
- Plan regular updates every 2-3 months
- Address critical bugs within 1 week
- Respond to app store reviews promptly

### Backup Strategy
- Keep secure backups of signing certificates
- Document all configuration and setup steps
- Maintain version control of all source code

## Contact Information

For deployment issues or questions:
- Technical Lead: [Your Name]
- Project Manager: [PM Name]
- Firebase Project: oratore-app
- Play Store: [Developer Account]
- App Store: [Developer Account]