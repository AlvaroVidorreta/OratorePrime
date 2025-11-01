# Oratore Release Build Script (PowerShell)
# This script builds the app for production deployment on Windows

param(
    [switch]$SkipTests,
    [switch]$AndroidOnly,
    [switch]$Help
)

# Configuration
$APP_NAME = "Oratore"
$VERSION_FILE = "pubspec.yaml"
$BUILD_DIR = "build"
$RELEASE_DIR = "release"

# Colors for output
$RED = "Red"
$GREEN = "Green"
$YELLOW = "Yellow"
$BLUE = "Blue"

# Functions
function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $BLUE
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor $GREEN
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor $YELLOW
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor $RED
}

function Show-Help {
    Write-Host @"
Oratore Release Build Script

Usage: .\build_release.ps1 [OPTIONS]

Options:
  -SkipTests     Skip running tests
  -AndroidOnly   Build only Android version
  -Help          Show this help message

Examples:
  .\build_release.ps1                    # Full build with tests
  .\build_release.ps1 -SkipTests         # Build without tests
  .\build_release.ps1 -AndroidOnly       # Android only build
"@
}

function Test-Dependencies {
    Write-Info "Checking dependencies..."
    
    # Check Flutter
    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
        Write-Error "Flutter is not installed or not in PATH"
        exit 1
    }
    
    # Check Flutter version
    $flutterVersion = (flutter --version | Select-Object -First 1).Split(' ')[1]
    Write-Info "Flutter version: $flutterVersion"
    
    # Check if we're in the right directory
    if (-not (Test-Path "pubspec.yaml")) {
        Write-Error "pubspec.yaml not found. Please run this script from the Flutter project root."
        exit 1
    }
    
    Write-Success "Dependencies check passed"
}

function Invoke-CleanBuild {
    Write-Info "Cleaning previous builds..."
    
    flutter clean
    flutter pub get
    
    # Remove old release directory
    if (Test-Path $RELEASE_DIR) {
        Remove-Item -Recurse -Force $RELEASE_DIR
    }
    New-Item -ItemType Directory -Path $RELEASE_DIR -Force | Out-Null
    
    Write-Success "Clean completed"
}

function Invoke-Tests {
    if ($SkipTests) {
        Write-Warning "Skipping tests as requested"
        return
    }
    
    Write-Info "Running tests..."
    
    # Run unit tests
    $testResult = flutter test --coverage
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Unit tests passed"
    } else {
        Write-Error "Unit tests failed"
        exit 1
    }
    
    # Run integration tests if they exist
    if (Test-Path "integration_test") {
        Write-Info "Running integration tests..."
        $integrationResult = flutter test integration_test/
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Integration tests passed"
        } else {
            Write-Warning "Integration tests failed, but continuing..."
        }
    }
}

function Invoke-CodeAnalysis {
    Write-Info "Analyzing code..."
    
    $analyzeResult = flutter analyze
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Code analysis passed"
    } else {
        Write-Error "Code analysis failed"
        exit 1
    }
}

function Build-Android {
    Write-Info "Building Android release..."
    
    # Check if signing configuration exists
    if (-not (Test-Path "android\key.properties")) {
        Write-Warning "Android signing configuration not found. Creating unsigned build."
        Write-Info "To create signed builds, copy android\key.properties.template to android\key.properties and configure signing."
    }
    
    # Build APK
    Write-Info "Building APK..."
    flutter build apk --release --split-per-abi
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "APK build completed"
        # Copy APK files to release directory
        $apkPath = "build\app\outputs\flutter-apk"
        if (Test-Path "$apkPath\app-arm64-v8a-release.apk") {
            Copy-Item "$apkPath\app-arm64-v8a-release.apk" "$RELEASE_DIR\oratore-arm64-v8a.apk"
        }
        if (Test-Path "$apkPath\app-armeabi-v7a-release.apk") {
            Copy-Item "$apkPath\app-armeabi-v7a-release.apk" "$RELEASE_DIR\oratore-armeabi-v7a.apk"
        }
        if (Test-Path "$apkPath\app-x86_64-release.apk") {
            Copy-Item "$apkPath\app-x86_64-release.apk" "$RELEASE_DIR\oratore-x86_64.apk"
        }
    } else {
        Write-Error "APK build failed"
        exit 1
    }
    
    # Build App Bundle for Play Store
    Write-Info "Building App Bundle..."
    flutter build appbundle --release
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "App Bundle build completed"
        if (Test-Path "build\app\outputs\bundle\release\app-release.aab") {
            Copy-Item "build\app\outputs\bundle\release\app-release.aab" "$RELEASE_DIR\oratore-release.aab"
        }
    } else {
        Write-Error "App Bundle build failed"
        exit 1
    }
}

function New-BuildInfo {
    Write-Info "Generating build information..."
    
    # Get version info
    $versionLine = Get-Content "pubspec.yaml" | Where-Object { $_ -match "version:" }
    $version = ($versionLine -split ":")[1].Trim()
    $buildDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $flutterVersion = flutter --version | Select-Object -First 1
    
    # Try to get git commit
    $gitCommit = "unknown"
    try {
        $gitCommit = git rev-parse --short HEAD 2>$null
    } catch {
        # Git not available or not a git repository
    }
    
    # Create build info file
    $buildInfo = @"
Oratore Release Build Information
================================

Version: $version
Build Date: $buildDate
Git Commit: $gitCommit
Flutter Version: $flutterVersion

Build Artifacts:
- Android APK (ARM64): oratore-arm64-v8a.apk
- Android APK (ARMv7): oratore-armeabi-v7a.apk
- Android APK (x86_64): oratore-x86_64.apk
- Android App Bundle: oratore-release.aab

Installation Instructions:
- Android: Install APK directly or upload AAB to Play Store

Notes:
- Ensure proper signing configuration for production releases
- Test on physical devices before distribution
- Follow platform-specific store guidelines
"@
    
    $buildInfo | Out-File -FilePath "$RELEASE_DIR\build_info.txt" -Encoding UTF8
    Write-Success "Build information generated"
}

function New-AppStoreAssets {
    Write-Info "Creating app store asset templates..."
    
    New-Item -ItemType Directory -Path "$RELEASE_DIR\app_store_assets" -Force | Out-Null
    
    # Create app description template
    $appDescription = @'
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
'@
    
    $appDescription | Out-File -FilePath "$RELEASE_DIR\app_store_assets\app_description.md" -Encoding UTF8
    
    # Create screenshot requirements
    $screenshotRequirements = @'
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
'@
    
    $screenshotRequirements | Out-File -FilePath "$RELEASE_DIR\app_store_assets\screenshot_requirements.md" -Encoding UTF8
    Write-Success "App store asset templates created"
}

function Main {
    if ($Help) {
        Show-Help
        return
    }
    
    Write-Info "Starting Oratore release build process..."
    
    # Build steps
    Test-Dependencies
    Invoke-CleanBuild
    Invoke-Tests
    Invoke-CodeAnalysis
    
    # Platform builds
    Build-Android
    
    # Documentation and assets
    New-BuildInfo
    New-AppStoreAssets
    
    Write-Success "Release build process completed!"
    Write-Info "Build artifacts available in: $RELEASE_DIR"
    Write-Info "Review build_info.txt for detailed information"
}

# Run main function
Main