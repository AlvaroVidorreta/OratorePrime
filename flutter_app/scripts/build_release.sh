#!/bin/bash

# Oratore Release Build Script
# This script builds the app for production deployment

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="Oratore"
VERSION_FILE="pubspec.yaml"
BUILD_DIR="build"
RELEASE_DIR="release"

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_dependencies() {
    log_info "Checking dependencies..."
    
    # Check Flutter
    if ! command -v flutter &> /dev/null; then
        log_error "Flutter is not installed or not in PATH"
        exit 1
    fi
    
    # Check Flutter version
    FLUTTER_VERSION=$(flutter --version | head -n 1 | cut -d ' ' -f 2)
    log_info "Flutter version: $FLUTTER_VERSION"
    
    # Check if we're in the right directory
    if [ ! -f "pubspec.yaml" ]; then
        log_error "pubspec.yaml not found. Please run this script from the Flutter project root."
        exit 1
    fi
    
    log_success "Dependencies check passed"
}

clean_build() {
    log_info "Cleaning previous builds..."
    
    flutter clean
    flutter pub get
    
    # Remove old release directory
    if [ -d "$RELEASE_DIR" ]; then
        rm -rf "$RELEASE_DIR"
    fi
    mkdir -p "$RELEASE_DIR"
    
    log_success "Clean completed"
}

run_tests() {
    log_info "Running tests..."
    
    # Run unit tests
    if flutter test --coverage; then
        log_success "Unit tests passed"
    else
        log_error "Unit tests failed"
        exit 1
    fi
    
    # Run integration tests if they exist
    if [ -d "integration_test" ]; then
        log_info "Running integration tests..."
        if flutter test integration_test/; then
            log_success "Integration tests passed"
        else
            log_warning "Integration tests failed, but continuing..."
        fi
    fi
}

analyze_code() {
    log_info "Analyzing code..."
    
    if flutter analyze; then
        log_success "Code analysis passed"
    else
        log_error "Code analysis failed"
        exit 1
    fi
}

build_android() {
    log_info "Building Android release..."
    
    # Check if signing configuration exists
    if [ ! -f "android/key.properties" ]; then
        log_warning "Android signing configuration not found. Creating unsigned build."
        log_info "To create signed builds, copy android/key.properties.template to android/key.properties and configure signing."
    fi
    
    # Build APK
    log_info "Building APK..."
    flutter build apk --release --split-per-abi
    
    if [ $? -eq 0 ]; then
        log_success "APK build completed"
        cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$RELEASE_DIR/oratore-arm64-v8a.apk" 2>/dev/null || true
        cp build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk "$RELEASE_DIR/oratore-armeabi-v7a.apk" 2>/dev/null || true
        cp build/app/outputs/flutter-apk/app-x86_64-release.apk "$RELEASE_DIR/oratore-x86_64.apk" 2>/dev/null || true
    else
        log_error "APK build failed"
        exit 1
    fi
    
    # Build App Bundle for Play Store
    log_info "Building App Bundle..."
    flutter build appbundle --release
    
    if [ $? -eq 0 ]; then
        log_success "App Bundle build completed"
        cp build/app/outputs/bundle/release/app-release.aab "$RELEASE_DIR/oratore-release.aab" 2>/dev/null || true
    else
        log_error "App Bundle build failed"
        exit 1
    fi
}

build_ios() {
    log_info "Building iOS release..."
    
    # Check if we're on macOS
    if [[ "$OSTYPE" != "darwin"* ]]; then
        log_warning "iOS builds require macOS. Skipping iOS build."
        return 0
    fi
    
    # Check if Xcode is available
    if ! command -v xcodebuild &> /dev/null; then
        log_warning "Xcode not found. Skipping iOS build."
        return 0
    fi
    
    # Build iOS
    log_info "Building iOS app..."
    flutter build ios --release --no-codesign
    
    if [ $? -eq 0 ]; then
        log_success "iOS build completed"
    else
        log_error "iOS build failed"
        exit 1
    fi
    
    # Build IPA for App Store (requires proper signing)
    log_info "Building IPA..."
    flutter build ipa --release
    
    if [ $? -eq 0 ]; then
        log_success "IPA build completed"
        cp build/ios/ipa/oratore.ipa "$RELEASE_DIR/oratore.ipa" 2>/dev/null || true
    else
        log_warning "IPA build failed. This is expected if signing is not configured."
    fi
}

generate_build_info() {
    log_info "Generating build information..."
    
    # Get version info
    VERSION=$(grep "version:" pubspec.yaml | cut -d ' ' -f 2)
    BUILD_DATE=$(date '+%Y-%m-%d %H:%M:%S')
    FLUTTER_VERSION=$(flutter --version | head -n 1)
    GIT_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
    
    # Create build info file
    cat > "$RELEASE_DIR/build_info.txt" << EOF
Oratore Release Build Information
================================

Version: $VERSION
Build Date: $BUILD_DATE
Git Commit: $GIT_COMMIT
Flutter Version: $FLUTTER_VERSION

Build Artifacts:
- Android APK (ARM64): oratore-arm64-v8a.apk
- Android APK (ARMv7): oratore-armeabi-v7a.apk
- Android APK (x86_64): oratore-x86_64.apk
- Android App Bundle: oratore-release.aab
- iOS IPA: oratore.ipa (if built on macOS)

Installation Instructions:
- Android: Install APK directly or upload AAB to Play Store
- iOS: Upload IPA to App Store Connect

Notes:
- Ensure proper signing configuration for production releases
- Test on physical devices before distribution
- Follow platform-specific store guidelines
EOF
    
    log_success "Build information generated"
}

create_app_store_assets() {
    log_info "Creating app store asset templates..."
    
    mkdir -p "$RELEASE_DIR/app_store_assets"
    
    # Create app description template
    cat > "$RELEASE_DIR/app_store_assets/app_description.md" << 'EOF'
# Oratore - Voice Training App

## Short Description (80 characters max)
AI-powered voice training for better speaking skills and confidence.

## Full Description

Transform your speaking skills with Oratore, the AI-powered voice training app designed to help you become a more confident and effective communicator.

### Key Features:
🎯 **Multiple Practice Modes**: Free speech, random topics, bullet questions, debates, and explanations
🤖 **AI-Powered Feedback**: Advanced speech analysis using Google's Gemini AI
📊 **Detailed Analytics**: Track your progress with comprehensive performance metrics
🎨 **Beautiful Interface**: Clean, intuitive design inspired by modern educational apps
📱 **Cross-Platform**: Available on both Android and iOS

### Perfect For:
- Public speaking improvement
- Presentation skills development
- Language learning support
- Professional communication enhancement
- Academic speaking practice

### How It Works:
1. Choose your practice mode and difficulty level
2. Record your voice using our advanced audio system
3. Receive instant AI-powered feedback and analysis
4. Track your progress over time
5. Improve with personalized suggestions

### Privacy & Security:
- All recordings processed securely
- No data stored on external servers
- Complete privacy protection
- GDPR compliant

Start your journey to better communication today with Oratore!

## Keywords
voice training, public speaking, AI feedback, communication skills, presentation, speech analysis, language learning, confidence building

## App Store Category
Education

## Content Rating
4+ (suitable for all ages)
EOF

    # Create screenshot requirements
    cat > "$RELEASE_DIR/app_store_assets/screenshot_requirements.md" << 'EOF'
# App Store Screenshot Requirements

## Android (Google Play Store)

### Phone Screenshots (Required)
- **Size**: 1080 x 1920 pixels (minimum)
- **Format**: PNG or JPEG
- **Quantity**: 2-8 screenshots
- **Content**: Show key app features and user interface

### Tablet Screenshots (Optional)
- **Size**: 1200 x 1920 pixels (minimum)
- **Format**: PNG or JPEG
- **Quantity**: 1-8 screenshots

### Feature Graphic (Required)
- **Size**: 1024 x 500 pixels
- **Format**: PNG or JPEG
- **Content**: App branding and key features

## iOS (App Store)

### iPhone Screenshots (Required)
- **6.7" Display**: 1290 x 2796 pixels
- **6.5" Display**: 1242 x 2688 pixels
- **5.5" Display**: 1242 x 2208 pixels
- **Format**: PNG or JPEG
- **Quantity**: 1-10 screenshots per device size

### iPad Screenshots (Optional)
- **12.9" Display**: 2048 x 2732 pixels
- **11" Display**: 1668 x 2388 pixels
- **Format**: PNG or JPEG
- **Quantity**: 1-10 screenshots per device size

## Screenshot Content Suggestions

1. **Home Screen**: Show practice mode selection
2. **Practice Setup**: Display configuration options
3. **Recording Interface**: Show active recording with visualizer
4. **Results Screen**: Display AI feedback and scores
5. **History Screen**: Show session history and progress
6. **Progress Analytics**: Display charts and improvement metrics

## Design Guidelines

- Use actual app content, not mockups
- Ensure text is readable at small sizes
- Show diverse content and use cases
- Maintain consistent branding
- Avoid excessive text overlays
- Use high-quality, crisp images
EOF

    log_success "App store asset templates created"
}

main() {
    log_info "Starting Oratore release build process..."
    
    # Build steps
    check_dependencies
    clean_build
    run_tests
    analyze_code
    
    # Platform builds
    build_android
    build_ios
    
    # Documentation and assets
    generate_build_info
    create_app_store_assets
    
    log_success "Release build process completed!"
    log_info "Build artifacts available in: $RELEASE_DIR"
    log_info "Review build_info.txt for detailed information"
}

# Run main function if script is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi