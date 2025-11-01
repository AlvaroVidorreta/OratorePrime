# iOS Signing Configuration

## Development Setup

1. Open the project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Configure signing in Xcode:
   - Select the Runner project in the navigator
   - Go to "Signing & Capabilities" tab
   - Set Team to your Apple Developer account
   - Set Bundle Identifier to `com.oratore.app`

## Production Configuration

### Bundle Identifier
- **Development**: `com.oratore.app.debug`
- **Production**: `com.oratore.app`

### Minimum Deployment Target
- **iOS 12.0** (as configured in Podfile and Info.plist)

### Required Capabilities
- **Background Modes**: Audio (for recording during app backgrounding)
- **Microphone Usage**: Required for voice recording

### Code Signing
1. **Development**: Use automatic signing with your Apple ID
2. **Production**: Use distribution certificate and provisioning profile

### App Store Configuration
- **App Name**: Oratore
- **Bundle ID**: com.oratore.app
- **Version**: 1.0.0
- **Build**: 1

## Build Commands

### Development Build
```bash
flutter build ios --debug
```

### Release Build
```bash
flutter build ios --release
```

### Archive for App Store
```bash
flutter build ipa --release
```

## Required Certificates

1. **iOS Development Certificate**: For development builds
2. **iOS Distribution Certificate**: For App Store submission
3. **Provisioning Profiles**: 
   - Development profile for testing
   - Distribution profile for App Store

## Security Notes

- Never commit certificates or private keys to version control
- Use Xcode's automatic signing for development
- Store distribution certificates securely
- Use App Store Connect for production app management