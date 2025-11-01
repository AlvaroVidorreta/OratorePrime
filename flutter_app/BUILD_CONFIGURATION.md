# Oratore Flutter App - Build Configuration

## Overview

This document outlines the build configuration for the Oratore Flutter app, including platform-specific settings, signing configurations, and deployment requirements.

## Platform Requirements

### Android
- **Minimum SDK**: API 21 (Android 5.0)
- **Target SDK**: Latest stable (configured via Flutter)
- **Compile SDK**: Latest stable (configured via Flutter)
- **Package Name**: `com.oratore.app`

### iOS
- **Minimum Version**: iOS 12.0
- **Bundle Identifier**: `com.oratore.app`
- **Deployment Target**: iOS 12.0+

## App Metadata

### Android
- **App Name**: Oratore
- **Package**: com.oratore.app
- **Debug Package**: com.oratore.app.debug
- **Version Code**: 1
- **Version Name**: 1.0.0

### iOS
- **Display Name**: Oratore
- **Bundle ID**: com.oratore.app
- **Version**: 1.0.0
- **Build**: 1

## Icons and Assets

### Android Icons Required
- **mdpi**: 48x48px (ic_launcher.png)
- **hdpi**: 72x72px (ic_launcher.png)
- **xhdpi**: 96x96px (ic_launcher.png)
- **xxhdpi**: 144x144px (ic_launcher.png)
- **xxxhdpi**: 192x192px (ic_launcher.png)

### iOS Icons Required
- **20pt**: 20x20, 40x40, 60x60
- **29pt**: 29x29, 58x58, 87x87
- **40pt**: 40x40, 80x80, 120x120
- **60pt**: 120x120, 180x180
- **76pt**: 76x76, 152x152
- **83.5pt**: 167x167
- **1024pt**: 1024x1024 (App Store)

## Splash Screen Configuration

### Android
- **Background Color**: #6366F1 (Indigo-500)
- **Logo**: Centered app icon
- **File**: `android/app/src/main/res/drawable/launch_background.xml`

### iOS
- **Background Color**: #6366F1 (Indigo-500)
- **Logo**: Centered 100x100 image
- **File**: `ios/Runner/Base.lproj/LaunchScreen.storyboard`

## Permissions

### Android (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-feature android:name="android.hardware.microphone" android:required="true" />
```

### iOS (Info.plist)
```xml
<key>NSMicrophoneUsageDescription</key>
<string>Oratore needs access to your microphone to record your voice for practice sessions and AI-powered feedback.</string>
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

## Signing Configuration

### Android
1. Generate keystore:
   ```bash
   keytool -genkey -v -keystore android/app/keystore/release.keystore -alias oratore-key -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Set environment variables:
   ```bash
   export ANDROID_KEYSTORE_PATH=android/app/keystore/release.keystore
   export ANDROID_KEYSTORE_PASSWORD=your_password
   export ANDROID_KEY_ALIAS=oratore-key
   export ANDROID_KEY_PASSWORD=your_key_password
   ```

### iOS
1. Configure in Xcode:
   - Open `ios/Runner.xcworkspace`
   - Set Team and Bundle Identifier
   - Configure signing certificates

## Build Commands

### Development
```bash
# Android Debug
flutter build apk --debug

# iOS Debug
flutter build ios --debug
```

### Production
```bash
# Android Release
flutter build apk --release
flutter build appbundle --release  # For Play Store

# iOS Release
flutter build ios --release
flutter build ipa --release  # For App Store
```

## Deployment Checklist

### Android (Google Play Store)
- [ ] Generate signed APK/AAB
- [ ] Test on multiple devices and Android versions
- [ ] Prepare store listing (description, screenshots, etc.)
- [ ] Configure Play Console settings
- [ ] Upload to Play Store for review

### iOS (App Store)
- [ ] Generate signed IPA
- [ ] Test on multiple devices and iOS versions
- [ ] Prepare App Store listing
- [ ] Upload to App Store Connect
- [ ] Submit for App Store review

## Security Notes

- Never commit keystore files or certificates to version control
- Use environment variables for sensitive configuration
- Store signing certificates securely with backups
- Use strong passwords for all signing materials
- Enable ProGuard/R8 for Android release builds
- Test thoroughly on physical devices before release

## Troubleshooting

### Common Android Issues
- **Build fails**: Check SDK versions and dependencies
- **Signing errors**: Verify keystore path and passwords
- **Permission errors**: Ensure all required permissions are declared

### Common iOS Issues
- **Code signing**: Verify certificates and provisioning profiles
- **Build errors**: Check Xcode project settings
- **Deployment target**: Ensure minimum iOS version compatibility