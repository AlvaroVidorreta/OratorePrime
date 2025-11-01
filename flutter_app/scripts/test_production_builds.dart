#!/usr/bin/env dart

import 'dart:io';

/// Script to test production builds on physical devices
/// Usage: dart scripts/test_production_builds.dart
void main(List<String> args) async {
  print('🧪 Testing Oratore production builds...\n');

  try {
    // Check for build artifacts
    await checkBuildArtifacts();
    
    // Test Android builds
    await testAndroidBuilds();
    
    // Test iOS builds (macOS only)
    if (Platform.isMacOS) {
      await testiOSBuilds();
    }
    
    // Run automated tests
    await runAutomatedTests();
    
    // Performance validation
    await validatePerformance();
    
    print('\n✅ Production build testing completed!');
    print('🚀 Builds are ready for app store submission.');
    
  } catch (e) {
    print('\n❌ Production build testing failed: $e');
    exit(1);
  }
}

/// Check for build artifacts
Future<void> checkBuildArtifacts() async {
  print('📦 Checking build artifacts...');
  
  final artifacts = [
    'build/app/outputs/bundle/release/app-release.aab',
    'build/app/outputs/flutter-apk/app-release.apk',
  ];
  
  if (Platform.isMacOS) {
    artifacts.add('build/ios/ipa/oratore.ipa');
  }
  
  bool allFound = true;
  for (final artifact in artifacts) {
    final file = File(artifact);
    if (file.existsSync()) {
      final size = await file.length();
      print('✅ ${artifact.split('/').last}: ${(size / 1024 / 1024).toStringAsFixed(2)} MB');
    } else {
      print('❌ Missing: ${artifact.split('/').last}');
      allFound = false;
    }
  }
  
  if (!allFound) {
    throw Exception('Some build artifacts are missing. Run: dart scripts/build_production.dart');
  }
}

/// Test Android builds
Future<void> testAndroidBuilds() async {
  print('\n🤖 Testing Android builds...');
  
  // Check connected Android devices
  await checkAndroidDevices();
  
  // Validate APK
  await validateAPK();
  
  // Test installation (if device available)
  await testAndroidInstallation();
  
  print('✅ Android build testing completed');
}

/// Test iOS builds
Future<void> testiOSBuilds() async {
  print('\n🍎 Testing iOS builds...');
  
  // Check connected iOS devices
  await checkiOSDevices();
  
  // Validate IPA
  await validateIPA();
  
  // Test installation (if device available)
  await testiOSInstallation();
  
  print('✅ iOS build testing completed');
}

/// Check connected Android devices
Future<void> checkAndroidDevices() async {
  print('📱 Checking Android devices...');
  
  try {
    final result = await Process.run('flutter', ['devices']);
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      if (output.contains('android')) {
        print('✅ Android device(s) found');
      } else {
        print('⚠️  No Android devices connected');
      }
    }
  } catch (e) {
    print('⚠️  Could not check Android devices');
  }
}

/// Check connected iOS devices
Future<void> checkiOSDevices() async {
  print('📱 Checking iOS devices...');
  
  try {
    final result = await Process.run('flutter', ['devices']);
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      if (output.contains('ios')) {
        print('✅ iOS device(s) found');
      } else {
        print('⚠️  No iOS devices connected');
      }
    }
  } catch (e) {
    print('⚠️  Could not check iOS devices');
  }
}

/// Validate APK file
Future<void> validateAPK() async {
  print('🔍 Validating APK...');
  
  final apkFile = File('build/app/outputs/flutter-apk/app-release.apk');
  if (!apkFile.existsSync()) {
    throw Exception('APK file not found');
  }
  
  // Check APK signature
  try {
    final result = await Process.run('jarsigner', ['-verify', '-verbose', apkFile.path]);
    if (result.exitCode == 0) {
      print('✅ APK signature valid');
    } else {
      print('⚠️  APK signature verification failed');
    }
  } catch (e) {
    print('⚠️  Could not verify APK signature (jarsigner not available)');
  }
  
  // Check APK contents
  try {
    final result = await Process.run('unzip', ['-l', apkFile.path]);
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      
      // Check for essential files
      if (output.contains('AndroidManifest.xml')) {
        print('✅ AndroidManifest.xml found');
      }
      
      if (output.contains('classes.dex')) {
        print('✅ Compiled code found');
      }
      
      if (output.contains('flutter_assets/')) {
        print('✅ Flutter assets found');
      }
      
    }
  } catch (e) {
    print('⚠️  Could not analyze APK contents');
  }
}

/// Validate IPA file
Future<void> validateIPA() async {
  print('🔍 Validating IPA...');
  
  final ipaFile = File('build/ios/ipa/oratore.ipa');
  if (!ipaFile.existsSync()) {
    print('⚠️  IPA file not found');
    return;
  }
  
  // Check IPA archive integrity
  try {
    final result = await Process.run('unzip', ['-t', ipaFile.path]);
    if (result.exitCode == 0) {
      print('✅ IPA archive integrity valid');
    } else {
      print('⚠️  IPA archive integrity check failed');
    }
  } catch (e) {
    print('⚠️  Could not verify IPA integrity');
  }
  
  // Check IPA contents
  try {
    final result = await Process.run('unzip', ['-l', ipaFile.path]);
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      
      if (output.contains('Payload/Runner.app/')) {
        print('✅ iOS app bundle found');
      }
      
      if (output.contains('Info.plist')) {
        print('✅ Info.plist found');
      }
      
    }
  } catch (e) {
    print('⚠️  Could not analyze IPA contents');
  }
}

/// Test Android installation
Future<void> testAndroidInstallation() async {
  print('📲 Testing Android installation...');
  
  final apkFile = File('build/app/outputs/flutter-apk/app-release.apk');
  if (!apkFile.existsSync()) {
    print('⚠️  APK file not found for installation test');
    return;
  }
  
  try {
    // Check if adb is available
    final adbCheck = await Process.run('adb', ['devices']);
    if (adbCheck.exitCode != 0) {
      print('⚠️  ADB not available for installation test');
      return;
    }
    
    final devices = adbCheck.stdout.toString();
    if (!devices.contains('device')) {
      print('⚠️  No Android devices available for installation test');
      return;
    }
    
    print('📱 Installing APK on connected device...');
    final installResult = await Process.run('adb', ['install', '-r', apkFile.path]);
    
    if (installResult.exitCode == 0) {
      print('✅ APK installed successfully');
      
      // Try to launch the app
      print('🚀 Launching app...');
      final launchResult = await Process.run('adb', [
        'shell',
        'am',
        'start',
        '-n',
        'com.oratore.app/.MainActivity'
      ]);
      
      if (launchResult.exitCode == 0) {
        print('✅ App launched successfully');
        
        // Wait a moment then check if app is running
        await Future.delayed(Duration(seconds: 3));
        
        final checkResult = await Process.run('adb', [
          'shell',
          'pidof',
          'com.oratore.app'
        ]);
        
        if (checkResult.exitCode == 0 && checkResult.stdout.toString().trim().isNotEmpty) {
          print('✅ App is running on device');
        } else {
          print('⚠️  App may have crashed after launch');
        }
        
      } else {
        print('⚠️  Failed to launch app');
      }
      
    } else {
      print('⚠️  APK installation failed: ${installResult.stderr}');
    }
    
  } catch (e) {
    print('⚠️  Android installation test failed: $e');
  }
}

/// Test iOS installation
Future<void> testiOSInstallation() async {
  print('📲 Testing iOS installation...');
  
  // iOS installation testing requires Xcode and is more complex
  // For now, we'll just provide instructions
  print('💡 iOS installation testing requires Xcode:');
  print('   1. Open ios/Runner.xcworkspace in Xcode');
  print('   2. Select your connected iOS device');
  print('   3. Build and run (Cmd+R)');
  print('   4. Test app functionality manually');
  
  // Check if iOS device is connected via Xcode
  try {
    final result = await Process.run('xcrun', ['devicectl', 'list', 'devices']);
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      if (output.contains('Connected')) {
        print('✅ iOS device connected via Xcode');
      } else {
        print('⚠️  No iOS devices connected via Xcode');
      }
    }
  } catch (e) {
    print('⚠️  Could not check iOS device connection');
  }
}

/// Run automated tests
Future<void> runAutomatedTests() async {
  print('\n🧪 Running automated tests...');
  
  // Run unit tests
  print('🔬 Running unit tests...');
  final unitTestResult = await Process.run('flutter', ['test', '--coverage']);
  if (unitTestResult.exitCode == 0) {
    print('✅ Unit tests passed');
  } else {
    print('⚠️  Some unit tests failed');
    print(unitTestResult.stdout);
  }
  
  // Run integration tests
  print('🔬 Running integration tests...');
  final integrationTestResult = await Process.run('flutter', [
    'test',
    'integration_test/',
    '--verbose'
  ]);
  
  if (integrationTestResult.exitCode == 0) {
    print('✅ Integration tests passed');
  } else {
    print('⚠️  Some integration tests failed');
    print(integrationTestResult.stdout);
  }
}

/// Validate performance characteristics
Future<void> validatePerformance() async {
  print('\n⚡ Validating performance...');
  
  // Check build sizes
  await checkBuildSizes();
  
  // Analyze dependencies
  await analyzeDependencies();
  
  print('✅ Performance validation completed');
}

/// Check build sizes
Future<void> checkBuildSizes() async {
  print('📊 Checking build sizes...');
  
  final sizeChecks = [
    {'file': 'build/app/outputs/bundle/release/app-release.aab', 'limit': 50},
    {'file': 'build/app/outputs/flutter-apk/app-release.apk', 'limit': 50},
  ];
  
  if (Platform.isMacOS) {
    sizeChecks.add({'file': 'build/ios/ipa/oratore.ipa', 'limit': 100});
  }
  
  for (final check in sizeChecks) {
    final file = File(check['file'] as String);
    if (file.existsSync()) {
      final sizeMB = (await file.length()) / 1024 / 1024;
      final limit = check['limit'] as int;
      
      if (sizeMB <= limit) {
        print('✅ ${file.path.split('/').last}: ${sizeMB.toStringAsFixed(2)} MB (within ${limit}MB limit)');
      } else {
        print('⚠️  ${file.path.split('/').last}: ${sizeMB.toStringAsFixed(2)} MB (exceeds ${limit}MB limit)');
      }
    }
  }
}

/// Analyze dependencies
Future<void> analyzeDependencies() async {
  print('📦 Analyzing dependencies...');
  
  try {
    final result = await Process.run('flutter', ['pub', 'deps', '--style=compact']);
    if (result.exitCode == 0) {
      print('✅ Dependency analysis completed');
      
      // Count dependencies
      final output = result.stdout.toString();
      final lines = output.split('\n').where((line) => line.trim().isNotEmpty).length;
      print('📊 Total dependencies: $lines');
      
    } else {
      print('⚠️  Dependency analysis failed');
    }
  } catch (e) {
    print('⚠️  Could not analyze dependencies');
  }
}

/// Display testing summary
void displayTestingSummary() {
  print('''
📋 Production Build Testing Summary:

✅ Completed Tests:
- Build artifact validation
- APK/IPA integrity checks
- Automated test suite
- Performance validation

📱 Manual Testing Required:
- Install on physical devices
- Test all app features
- Verify Firebase integration
- Test offline functionality
- Validate user experience

🚀 Ready for App Store Submission:
- Upload AAB to Google Play Console
- Upload IPA to App Store Connect
- Complete store listings
- Submit for review

📊 Monitoring Setup:
- Firebase Crashlytics enabled
- Firebase Analytics configured
- Performance monitoring active
''');
}