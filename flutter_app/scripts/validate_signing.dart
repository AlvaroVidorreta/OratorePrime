#!/usr/bin/env dart

import 'dart:io';

/// Script to validate production signing configuration
/// Usage: dart scripts/validate_signing.dart
void main(List<String> args) async {
  print('🔍 Validating production signing configuration...\n');

  try {
    final androidValid = await validateAndroidSigning();
    final iosValid = Platform.isMacOS ? await validateiOSSigning() : true;
    
    if (androidValid && iosValid) {
      print('\n✅ All signing configurations are valid!');
      print('🚀 Ready to build production releases.');
    } else {
      print('\n❌ Some signing configurations need attention.');
      exit(1);
    }
    
  } catch (e) {
    print('\n❌ Validation failed: $e');
    exit(1);
  }
}

/// Validate Android signing configuration
Future<bool> validateAndroidSigning() async {
  print('🤖 Validating Android signing...');
  
  bool isValid = true;
  final issues = <String>[];
  
  // Check keystore file
  final keystoreFile = File('android/app/keystore/release.keystore');
  if (keystoreFile.existsSync()) {
    print('✅ Keystore file exists');
  } else {
    issues.add('Keystore file not found: android/app/keystore/release.keystore');
    isValid = false;
  }
  
  // Check key.properties file
  final keyPropertiesFile = File('android/key.properties');
  if (keyPropertiesFile.existsSync()) {
    print('✅ key.properties file exists');
    
    // Validate key.properties content
    final content = await keyPropertiesFile.readAsString();
    final requiredKeys = ['storePassword', 'keyPassword', 'keyAlias', 'storeFile'];
    
    for (final key in requiredKeys) {
      if (content.contains('$key=') && !content.contains('$key=YOUR_')) {
        print('✅ $key configured');
      } else {
        issues.add('$key not properly configured in key.properties');
        isValid = false;
      }
    }
  } else {
    issues.add('key.properties file not found');
    isValid = false;
  }
  
  // Check build.gradle configuration
  final buildGradleFile = File('android/app/build.gradle');
  if (buildGradleFile.existsSync()) {
    final content = await buildGradleFile.readAsString();
    
    if (content.contains('signingConfigs') && content.contains('release')) {
      print('✅ Release signing configuration found in build.gradle');
    } else {
      issues.add('Release signing configuration not found in build.gradle');
      isValid = false;
    }
  } else {
    issues.add('build.gradle file not found');
    isValid = false;
  }
  
  // Check if key.properties is in .gitignore
  final gitignoreFile = File('android/.gitignore');
  if (gitignoreFile.existsSync()) {
    final content = await gitignoreFile.readAsString();
    if (content.contains('key.properties')) {
      print('✅ key.properties excluded from version control');
    } else {
      issues.add('key.properties should be added to .gitignore');
      // This is a warning, not a failure
    }
  }
  
  if (issues.isNotEmpty) {
    print('\n❌ Android signing issues:');
    for (final issue in issues) {
      print('   - $issue');
    }
  }
  
  return isValid;
}

/// Validate iOS signing configuration
Future<bool> validateiOSSigning() async {
  print('🍎 Validating iOS signing...');
  
  if (!Platform.isMacOS) {
    print('⚠️  Skipping iOS validation (requires macOS)');
    return true;
  }
  
  bool isValid = true;
  final issues = <String>[];
  
  // Check Xcode workspace
  final workspaceFile = File('ios/Runner.xcworkspace/contents.xcworkspacedata');
  if (workspaceFile.existsSync()) {
    print('✅ Xcode workspace exists');
  } else {
    issues.add('Xcode workspace not found');
    isValid = false;
  }
  
  // Check Info.plist
  final infoPlistFile = File('ios/Runner/Info.plist');
  if (infoPlistFile.existsSync()) {
    print('✅ Info.plist exists');
    
    final content = await infoPlistFile.readAsString();
    
    // Check bundle identifier
    if (content.contains('<string>com.oratore.app</string>')) {
      print('✅ Bundle identifier configured');
    } else {
      issues.add('Bundle identifier not set to com.oratore.app');
      isValid = false;
    }
    
    // Check microphone permission
    if (content.contains('NSMicrophoneUsageDescription')) {
      print('✅ Microphone usage description present');
    } else {
      issues.add('NSMicrophoneUsageDescription missing from Info.plist');
      isValid = false;
    }
    
    // Check background modes
    if (content.contains('UIBackgroundModes') && content.contains('audio')) {
      print('✅ Background audio mode configured');
    } else {
      issues.add('Background audio mode not configured');
      isValid = false;
    }
    
  } else {
    issues.add('Info.plist not found');
    isValid = false;
  }
  
  // Check for development certificates
  try {
    final result = await Process.run('security', [
      'find-identity',
      '-v',
      '-p',
      'codesigning'
    ]);
    
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      
      if (output.contains('iPhone Developer') || 
          output.contains('Apple Development') ||
          output.contains('iPhone Distribution') || 
          output.contains('Apple Distribution')) {
        print('✅ Code signing certificates found');
      } else {
        issues.add('No code signing certificates found');
        isValid = false;
      }
    }
  } catch (e) {
    issues.add('Could not check code signing certificates');
    // This is a warning, not a failure for validation
  }
  
  // Check Podfile
  final podfile = File('ios/Podfile');
  if (podfile.existsSync()) {
    final content = await podfile.readAsString();
    if (content.contains('platform :ios, \'12.0\'')) {
      print('✅ iOS deployment target set to 12.0');
    } else {
      issues.add('iOS deployment target not set to 12.0');
      // This is a warning, not a failure
    }
  }
  
  if (issues.isNotEmpty) {
    print('\n❌ iOS signing issues:');
    for (final issue in issues) {
      print('   - $issue');
    }
  }
  
  return isValid;
}

/// Test build to verify signing works
Future<void> testBuilds() async {
  print('🧪 Testing production builds...');
  
  // Test Android build
  print('\n📱 Testing Android build...');
  try {
    final result = await Process.run('flutter', [
      'build',
      'appbundle',
      '--release',
      '--verbose'
    ]);
    
    if (result.exitCode == 0) {
      print('✅ Android build successful');
    } else {
      print('❌ Android build failed:');
      print(result.stderr);
    }
  } catch (e) {
    print('❌ Android build test failed: $e');
  }
  
  // Test iOS build (macOS only)
  if (Platform.isMacOS) {
    print('\n🍎 Testing iOS build...');
    try {
      final result = await Process.run('flutter', [
        'build',
        'ios',
        '--release',
        '--no-codesign',
        '--verbose'
      ]);
      
      if (result.exitCode == 0) {
        print('✅ iOS build successful');
      } else {
        print('❌ iOS build failed:');
        print(result.stderr);
      }
    } catch (e) {
      print('❌ iOS build test failed: $e');
    }
  }
}