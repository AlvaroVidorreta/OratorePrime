#!/usr/bin/env dart

import 'dart:io';

/// Script to build production releases for Android and iOS
/// Usage: dart scripts/build_production.dart [android|ios|all]
void main(List<String> args) async {
  print('🏗️  Building Oratore production releases...\n');

  final platform = args.isNotEmpty ? args[0].toLowerCase() : 'all';
  
  try {
    // Pre-build validation
    await validateEnvironment();
    
    // Clean previous builds
    await cleanBuilds();
    
    // Build based on platform
    switch (platform) {
      case 'android':
        await buildAndroid();
        break;
      case 'ios':
        await buildiOS();
        break;
      case 'all':
      default:
        await buildAndroid();
        if (Platform.isMacOS) {
          await buildiOS();
        } else {
          print('\n⚠️  Skipping iOS build (requires macOS)');
        }
        break;
    }
    
    // Post-build validation
    await validateBuilds();
    
    print('\n✅ Production builds completed successfully!');
    print('📦 Build artifacts ready for distribution.');
    
  } catch (e) {
    print('\n❌ Production build failed: $e');
    exit(1);
  }
}

/// Validate build environment
Future<void> validateEnvironment() async {
  print('🔍 Validating build environment...');
  
  // Check Flutter installation
  try {
    final result = await Process.run('flutter', ['--version']);
    if (result.exitCode == 0) {
      print('✅ Flutter SDK available');
    } else {
      throw Exception('Flutter SDK not working properly');
    }
  } catch (e) {
    throw Exception('Flutter SDK not found in PATH');
  }
  
  // Check dependencies
  print('📦 Checking dependencies...');
  final pubGetResult = await Process.run('flutter', ['pub', 'get']);
  if (pubGetResult.exitCode == 0) {
    print('✅ Dependencies resolved');
  } else {
    throw Exception('Failed to resolve dependencies');
  }
  
  // Validate configuration
  await validateConfiguration();
  
  print('✅ Build environment validated');
}

/// Validate app configuration
Future<void> validateConfiguration() async {
  print('⚙️  Validating app configuration...');
  
  // Check API key configuration
  final configFile = File('lib/core/config/app_config.dart');
  if (configFile.existsSync()) {
    final content = await configFile.readAsString();
    if (content.contains('Dummy')) {
      throw Exception('API keys not configured - still using dummy values');
    }
    print('✅ API configuration validated');
  } else {
    throw Exception('App configuration file not found');
  }
  
  // Check Firebase configuration
  final androidFirebase = File('android/app/google-services.json');
  final iosFirebase = File('ios/Runner/GoogleService-Info.plist');
  
  if (androidFirebase.existsSync()) {
    print('✅ Android Firebase configuration found');
  } else {
    throw Exception('Android Firebase configuration missing');
  }
  
  if (Platform.isMacOS && iosFirebase.existsSync()) {
    print('✅ iOS Firebase configuration found');
  } else if (Platform.isMacOS) {
    throw Exception('iOS Firebase configuration missing');
  }
}

/// Clean previous builds
Future<void> cleanBuilds() async {
  print('🧹 Cleaning previous builds...');
  
  final cleanResult = await Process.run('flutter', ['clean']);
  if (cleanResult.exitCode == 0) {
    print('✅ Build cache cleaned');
  } else {
    print('⚠️  Failed to clean build cache');
  }
  
  // Remove old build artifacts
  final buildDir = Directory('build');
  if (buildDir.existsSync()) {
    await buildDir.delete(recursive: true);
    print('✅ Build directory cleaned');
  }
}

/// Build Android production release
Future<void> buildAndroid() async {
  print('\n🤖 Building Android production release...');
  
  // Validate Android signing
  await validateAndroidSigning();
  
  // Build AAB (recommended for Play Store)
  print('📦 Building Android App Bundle (AAB)...');
  final aabResult = await Process.run('flutter', [
    'build',
    'appbundle',
    '--release',
    '--verbose'
  ]);
  
  if (aabResult.exitCode == 0) {
    print('✅ Android App Bundle built successfully');
    
    // Check AAB file
    final aabFile = File('build/app/outputs/bundle/release/app-release.aab');
    if (aabFile.existsSync()) {
      final size = await aabFile.length();
      print('📊 AAB size: ${(size / 1024 / 1024).toStringAsFixed(2)} MB');
    }
  } else {
    throw Exception('Android App Bundle build failed:\n${aabResult.stderr}');
  }
  
  // Build APK (for testing)
  print('📦 Building Android APK...');
  final apkResult = await Process.run('flutter', [
    'build',
    'apk',
    '--release',
    '--verbose'
  ]);
  
  if (apkResult.exitCode == 0) {
    print('✅ Android APK built successfully');
    
    // Check APK file
    final apkFile = File('build/app/outputs/flutter-apk/app-release.apk');
    if (apkFile.existsSync()) {
      final size = await apkFile.length();
      print('📊 APK size: ${(size / 1024 / 1024).toStringAsFixed(2)} MB');
    }
  } else {
    throw Exception('Android APK build failed:\n${apkResult.stderr}');
  }
  
  print('✅ Android builds completed');
}

/// Build iOS production release
Future<void> buildiOS() async {
  print('\n🍎 Building iOS production release...');
  
  if (!Platform.isMacOS) {
    throw Exception('iOS builds require macOS');
  }
  
  // Validate iOS signing
  await validateiOSSigning();
  
  // Build iOS release
  print('📦 Building iOS release...');
  final iosResult = await Process.run('flutter', [
    'build',
    'ios',
    '--release',
    '--verbose'
  ]);
  
  if (iosResult.exitCode == 0) {
    print('✅ iOS build completed successfully');
  } else {
    throw Exception('iOS build failed:\n${iosResult.stderr}');
  }
  
  // Build IPA for App Store
  print('📦 Building IPA for App Store...');
  final ipaResult = await Process.run('flutter', [
    'build',
    'ipa',
    '--release',
    '--verbose'
  ]);
  
  if (ipaResult.exitCode == 0) {
    print('✅ IPA built successfully');
    
    // Check IPA file
    final ipaFile = File('build/ios/ipa/oratore.ipa');
    if (ipaFile.existsSync()) {
      final size = await ipaFile.length();
      print('📊 IPA size: ${(size / 1024 / 1024).toStringAsFixed(2)} MB');
    }
  } else {
    print('⚠️  IPA build failed (may require Xcode configuration):\n${ipaResult.stderr}');
    print('💡 You can create IPA manually using Xcode:');
    print('   1. Open ios/Runner.xcworkspace');
    print('   2. Product → Archive');
    print('   3. Distribute App → App Store Connect');
  }
  
  print('✅ iOS builds completed');
}

/// Validate Android signing configuration
Future<void> validateAndroidSigning() async {
  final keystoreFile = File('android/app/keystore/release.keystore');
  final keyPropertiesFile = File('android/key.properties');
  
  if (!keystoreFile.existsSync()) {
    throw Exception('Android keystore not found. Run: dart scripts/generate_android_keystore.dart');
  }
  
  if (!keyPropertiesFile.existsSync()) {
    throw Exception('Android key.properties not found. Run: dart scripts/generate_android_keystore.dart');
  }
  
  print('✅ Android signing configuration validated');
}

/// Validate iOS signing configuration
Future<void> validateiOSSigning() async {
  // Check Xcode workspace
  final workspaceFile = File('ios/Runner.xcworkspace/contents.xcworkspacedata');
  if (!workspaceFile.existsSync()) {
    throw Exception('Xcode workspace not found');
  }
  
  // Check for signing certificates
  try {
    final result = await Process.run('security', [
      'find-identity',
      '-v',
      '-p',
      'codesigning'
    ]);
    
    if (result.exitCode != 0 || !result.stdout.toString().contains('iPhone')) {
      print('⚠️  No iOS signing certificates found');
      print('💡 Configure signing in Xcode or run: dart scripts/setup_ios_signing.dart');
    }
  } catch (e) {
    print('⚠️  Could not check iOS signing certificates');
  }
  
  print('✅ iOS signing configuration checked');
}

/// Validate built artifacts
Future<void> validateBuilds() async {
  print('\n🔍 Validating build artifacts...');
  
  // Check Android builds
  final aabFile = File('build/app/outputs/bundle/release/app-release.aab');
  final apkFile = File('build/app/outputs/flutter-apk/app-release.apk');
  
  if (aabFile.existsSync()) {
    print('✅ Android App Bundle found');
    await validateAndroidArtifact(aabFile.path, 'AAB');
  }
  
  if (apkFile.existsSync()) {
    print('✅ Android APK found');
    await validateAndroidArtifact(apkFile.path, 'APK');
  }
  
  // Check iOS builds
  if (Platform.isMacOS) {
    final ipaFile = File('build/ios/ipa/oratore.ipa');
    if (ipaFile.existsSync()) {
      print('✅ iOS IPA found');
      await validateiOSArtifact(ipaFile.path);
    }
  }
  
  print('✅ Build artifacts validated');
}

/// Validate Android build artifact
Future<void> validateAndroidArtifact(String filePath, String type) async {
  try {
    // Check if file is signed (basic check)
    final result = await Process.run('jarsigner', ['-verify', filePath]);
    if (result.exitCode == 0) {
      print('✅ $type is properly signed');
    } else {
      print('⚠️  $type signature verification failed');
    }
  } catch (e) {
    print('⚠️  Could not verify $type signature (jarsigner not found)');
  }
}

/// Validate iOS build artifact
Future<void> validateiOSArtifact(String filePath) async {
  try {
    // Basic IPA validation
    final result = await Process.run('unzip', ['-t', filePath]);
    if (result.exitCode == 0) {
      print('✅ IPA archive is valid');
    } else {
      print('⚠️  IPA archive validation failed');
    }
  } catch (e) {
    print('⚠️  Could not validate IPA archive');
  }
}

/// Display build summary
void displayBuildSummary() {
  print('''
📋 Build Summary:

Android Artifacts:
- AAB: build/app/outputs/bundle/release/app-release.aab
- APK: build/app/outputs/flutter-apk/app-release.apk

iOS Artifacts (macOS only):
- IPA: build/ios/ipa/oratore.ipa

Next Steps:
1. Test builds on physical devices
2. Upload to app stores for review
3. Monitor crash reports and analytics

Distribution:
- Google Play Store: Upload AAB file
- Apple App Store: Upload IPA via Xcode or Transporter
''');
}