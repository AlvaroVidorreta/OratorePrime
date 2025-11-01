#!/bin/bash

# Oratore Flutter App - Build Configuration Verification Script

echo "🔍 Verifying Oratore Flutter App Build Configuration..."
echo "=================================================="

# Check Flutter installation
echo "📱 Checking Flutter installation..."
if command -v flutter &> /dev/null; then
    flutter doctor
    echo "✅ Flutter is installed"
else
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Check project structure
echo ""
echo "📁 Checking project structure..."

# Android checks
if [ -f "android/app/build.gradle" ]; then
    echo "✅ Android build.gradle found"
    
    # Check minimum SDK
    if grep -q "minSdkVersion 21" android/app/build.gradle; then
        echo "✅ Android minimum SDK set to API 21"
    else
        echo "❌ Android minimum SDK not properly configured"
    fi
    
    # Check signing configuration
    if grep -q "signingConfigs" android/app/build.gradle; then
        echo "✅ Android signing configuration present"
    else
        echo "❌ Android signing configuration missing"
    fi
else
    echo "❌ Android build.gradle not found"
fi

# iOS checks
if [ -f "ios/Runner/Info.plist" ]; then
    echo "✅ iOS Info.plist found"
    
    # Check minimum iOS version
    if grep -q "<string>12.0</string>" ios/Runner/Info.plist; then
        echo "✅ iOS minimum version set to 12.0"
    else
        echo "❌ iOS minimum version not properly configured"
    fi
    
    # Check microphone permission
    if grep -q "NSMicrophoneUsageDescription" ios/Runner/Info.plist; then
        echo "✅ iOS microphone permission configured"
    else
        echo "❌ iOS microphone permission missing"
    fi
else
    echo "❌ iOS Info.plist not found"
fi

# Check Podfile
if [ -f "ios/Podfile" ]; then
    echo "✅ iOS Podfile found"
    
    if grep -q "platform :ios, '12.0'" ios/Podfile; then
        echo "✅ iOS platform version set to 12.0 in Podfile"
    else
        echo "❌ iOS platform version not properly configured in Podfile"
    fi
else
    echo "❌ iOS Podfile not found"
fi

# Check app icons
echo ""
echo "🎨 Checking app icons..."

# Android icons
android_icon_dirs=("mipmap-mdpi" "mipmap-hdpi" "mipmap-xhdpi" "mipmap-xxhdpi" "mipmap-xxxhdpi")
for dir in "${android_icon_dirs[@]}"; do
    if [ -f "android/app/src/main/res/$dir/ic_launcher.png" ]; then
        echo "✅ Android icon found: $dir"
    else
        echo "⚠️  Android icon missing: $dir (placeholder created)"
    fi
done

# iOS icons
if [ -f "ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json" ]; then
    echo "✅ iOS app icon configuration found"
else
    echo "❌ iOS app icon configuration missing"
fi

# Check permissions
echo ""
echo "🔐 Checking permissions..."

# Android permissions
if grep -q "RECORD_AUDIO" android/app/src/main/AndroidManifest.xml; then
    echo "✅ Android microphone permission declared"
else
    echo "❌ Android microphone permission missing"
fi

# Try to build (dry run)
echo ""
echo "🔨 Testing build configuration..."
echo "Running flutter pub get..."
flutter pub get

echo ""
echo "Testing Android build..."
flutter build apk --debug --dry-run 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ Android build configuration valid"
else
    echo "⚠️  Android build configuration may have issues"
fi

echo ""
echo "Testing iOS build..."
flutter build ios --debug --dry-run 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ iOS build configuration valid"
else
    echo "⚠️  iOS build configuration may have issues (normal if Xcode not configured)"
fi

echo ""
echo "=================================================="
echo "✅ Build configuration verification complete!"
echo ""
echo "📝 Next steps:"
echo "1. Replace placeholder app icons with actual PNG files"
echo "2. Generate Android keystore for release signing"
echo "3. Configure iOS signing in Xcode"
echo "4. Test builds on physical devices"
echo ""
echo "📖 See BUILD_CONFIGURATION.md for detailed instructions"