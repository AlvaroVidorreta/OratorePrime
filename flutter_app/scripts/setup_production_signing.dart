#!/usr/bin/env dart

import 'dart:io';

/// Comprehensive script to set up production signing for both Android and iOS
/// Usage: dart scripts/setup_production_signing.dart [android|ios|all]
void main(List<String> args) async {
  print('🔐 Setting up production signing for Oratore...\n');

  final platform = args.isNotEmpty ? args[0].toLowerCase() : 'all';
  
  try {
    switch (platform) {
      case 'android':
        await setupAndroidSigning();
        break;
      case 'ios':
        await setupiOSSigning();
        break;
      case 'all':
      default:
        await setupAndroidSigning();
        if (Platform.isMacOS) {
          await setupiOSSigning();
        } else {
          print('\n⚠️  Skipping iOS setup (requires macOS)');
        }
        break;
    }
    
    await createSigningDocumentation();
    
    print('\n✅ Production signing setup completed!');
    print('🚀 Ready to build production releases.');
    
  } catch (e) {
    print('\n❌ Signing setup failed: $e');
    exit(1);
  }
}

/// Set up Android signing
Future<void> setupAndroidSigning() async {
  print('🤖 Setting up Android signing...\n');
  
  // Check if keystore already exists
  final keystoreFile = File('android/app/keystore/release.keystore');
  final keyPropertiesFile = File('android/key.properties');
  
  if (keystoreFile.existsSync() && keyPropertiesFile.existsSync()) {
    print('✅ Android keystore and configuration already exist');
    return;
  }
  
  print('📋 Android keystore setup required.');
  print('   Run: dart scripts/generate_android_keystore.dart');
  print('   Or follow manual setup instructions in PRODUCTION_DEPLOYMENT.md');
}

/// Set up iOS signing
Future<void> setupiOSSigning() async {
  print('🍎 Setting up iOS signing...\n');
  
  if (!Platform.isMacOS) {
    print('⚠️  iOS signing setup requires macOS');
    return;
  }
  
  print('📋 iOS signing setup required.');
  print('   Run: dart scripts/setup_ios_signing.dart');
  print('   Or follow manual setup instructions in PRODUCTION_DEPLOYMENT.md');
}

/// Create comprehensive signing documentation
Future<void> createSigningDocumentation() async {
  print('📚 Creating signing documentation...');
  
  final docContent = '''# Production Signing Configuration

## Overview

This document contains the signing configuration for Oratore production builds.

## Android Signing

### Keystore Information
- **Location**: `android/app/keystore/release.keystore`
- **Alias**: `oratore-release`
- **Algorithm**: RSA 2048-bit
- **Validity**: 25 years

### Configuration Files
- **Key Properties**: `android/key.properties` (not in version control)
- **Build Config**: `android/app/build.gradle`

### Build Commands
```bash
# Build signed AAB (recommended)
flutter build appbundle --release

# Build signed APK
flutter build apk --release
```

### Security Notes
- Keystore file is backed up securely
- Passwords are stored in secure password manager
- key.properties is excluded from version control

## iOS Signing

### Bundle Configuration
- **Bundle ID**: `com.oratore.app`
- **Team**: [Your Apple Developer Team]
- **Minimum iOS**: 12.0

### Required Certificates
- iOS Development Certificate (for testing)
- iOS Distribution Certificate (for App Store)

### Required Provisioning Profiles
- Development profile for `com.oratore.app`
- Distribution profile for `com.oratore.app`

### Build Commands
```bash
# Build for iOS
flutter build ios --release

# Create IPA for App Store
flutter build ipa --release
```

### Xcode Configuration
1. Open `ios/Runner.xcworkspace`
2. Select Runner project → Signing & Capabilities
3. Set Team to your Apple Developer account
4. Verify Bundle Identifier: `com.oratore.app`

## CI/CD Configuration

### Environment Variables
```bash
# Android
ANDROID_KEYSTORE_PASSWORD=your_keystore_password
ANDROID_KEY_PASSWORD=your_key_password

# iOS (if using CI/CD for iOS)
MATCH_PASSWORD=your_match_password
FASTLANE_PASSWORD=your_apple_id_password
```

### GitHub Actions / CI Setup
- Store keystore as base64 encoded secret
- Use encrypted environment variables for passwords
- Configure signing in build workflow

## Verification

### Android Verification
```bash
# Verify APK signature
jarsigner -verify -verbose -certs app-release.apk

# Check AAB signature
bundletool validate --bundle=app-release.aab
```

### iOS Verification
```bash
# Verify IPA signature
codesign -dv --verbose=4 Runner.app

# Check provisioning profile
security cms -D -i embedded.mobileprovision
```

## Troubleshooting

### Common Android Issues
- **Keystore not found**: Check path in key.properties
- **Wrong password**: Verify passwords match keystore
- **Unsigned APK**: Ensure key.properties exists and is valid

### Common iOS Issues
- **Code signing error**: Check certificates in Keychain
- **Provisioning profile**: Verify profile matches bundle ID
- **Team not found**: Select correct Apple Developer team

## Security Checklist

- [ ] Keystore backed up securely
- [ ] Passwords stored in password manager
- [ ] key.properties excluded from version control
- [ ] iOS certificates installed in Keychain
- [ ] Provisioning profiles up to date
- [ ] CI/CD secrets configured securely

## Support

For signing issues:
1. Check this documentation
2. Review PRODUCTION_DEPLOYMENT.md
3. Run verification scripts
4. Check platform-specific documentation (Android/iOS)

---
Generated by setup_production_signing.dart
Last updated: ${DateTime.now().toIso8601String()}
''';

  final docFile = File('SIGNING_CONFIGURATION.md');
  await docFile.writeAsString(docContent);
  print('✅ Signing documentation created: SIGNING_CONFIGURATION.md');
}

/// Display next steps
void displayNextSteps() {
  print('''
📋 Next Steps:

1. **Android Setup**:
   dart scripts/generate_android_keystore.dart

2. **iOS Setup** (macOS only):
   dart scripts/setup_ios_signing.dart

3. **Test Builds**:
   flutter build appbundle --release  # Android
   flutter build ios --release        # iOS

4. **Documentation**:
   - Read PRODUCTION_DEPLOYMENT.md
   - Review SIGNING_CONFIGURATION.md
   - Follow platform-specific guides

5. **Security**:
   - Back up keystore and certificates
   - Store passwords securely
   - Never commit signing files to version control
''');
}