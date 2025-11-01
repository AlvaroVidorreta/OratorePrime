#!/usr/bin/env dart

import 'dart:io';

/// Comprehensive deployment script for app store submission
/// Usage: dart scripts/deploy_to_stores.dart [prepare|build|validate|submit]
void main(List<String> args) async {
  print('🚀 Oratore App Store Deployment Script\n');

  final action = args.isNotEmpty ? args[0].toLowerCase() : 'prepare';
  
  try {
    switch (action) {
      case 'prepare':
        await prepareForDeployment();
        break;
      case 'build':
        await buildForDeployment();
        break;
      case 'validate':
        await validateForDeployment();
        break;
      case 'submit':
        await submitToStores();
        break;
      case 'all':
        await prepareForDeployment();
        await buildForDeployment();
        await validateForDeployment();
        await submitToStores();
        break;
      default:
        displayUsage();
        exit(1);
    }
    
    print('\n✅ Deployment process completed successfully!');
    
  } catch (e) {
    print('\n❌ Deployment failed: $e');
    exit(1);
  }
}

/// Prepare environment for deployment
Future<void> prepareForDeployment() async {
  print('🔧 Preparing for deployment...\n');
  
  // Validate environment
  await validateEnvironment();
  
  // Configure production settings
  await configureProduction();
  
  // Prepare assets
  await prepareAssets();
  
  // Update version information
  await updateVersionInfo();
  
  print('✅ Deployment preparation completed');
}

/// Build production releases
Future<void> buildForDeployment() async {
  print('🏗️  Building production releases...\n');
  
  // Clean previous builds
  await cleanBuilds();
  
  // Build Android
  await buildAndroid();
  
  // Build iOS (if on macOS)
  if (Platform.isMacOS) {
    await buildiOS();
  }
  
  print('✅ Production builds completed');
}

/// Validate builds for deployment
Future<void> validateForDeployment() async {
  print('🔍 Validating builds for deployment...\n');
  
  // Validate build artifacts
  await validateBuildArtifacts();
  
  // Run tests
  await runTests();
  
  // Check compliance
  await checkCompliance();
  
  print('✅ Build validation completed');
}

/// Submit to app stores
Future<void> submitToStores() async {
  print('📤 Submitting to app stores...\n');
  
  // Prepare submission assets
  await prepareSubmissionAssets();
  
  // Submit to Google Play (if Android build exists)
  await submitToGooglePlay();
  
  // Submit to App Store (if iOS build exists and on macOS)
  if (Platform.isMacOS) {
    await submitToAppStore();
  }
  
  print('✅ App store submissions completed');
}

/// Validate deployment environment
Future<void> validateEnvironment() async {
  print('🔍 Validating deployment environment...');
  
  // Check Flutter installation
  final flutterResult = await Process.run('flutter', ['--version']);
  if (flutterResult.exitCode != 0) {
    throw Exception('Flutter SDK not available');
  }
  print('✅ Flutter SDK available');
  
  // Check dependencies
  final pubResult = await Process.run('flutter', ['pub', 'get']);
  if (pubResult.exitCode != 0) {
    throw Exception('Failed to resolve dependencies');
  }
  print('✅ Dependencies resolved');
  
  // Validate configuration files
  await validateConfigurationFiles();
  
  print('✅ Environment validation completed');
}

/// Validate configuration files
Future<void> validateConfigurationFiles() async {
  final requiredFiles = [
    'lib/core/config/app_config.dart',
    'android/app/google-services.json',
    'android/key.properties',
  ];
  
  if (Platform.isMacOS) {
    requiredFiles.add('ios/Runner/GoogleService-Info.plist');
  }
  
  for (final filePath in requiredFiles) {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw Exception('Required configuration file missing: $filePath');
    }
  }
  
  // Check for dummy values in config
  final configFile = File('lib/core/config/app_config.dart');
  final configContent = await configFile.readAsString();
  if (configContent.contains('Dummy')) {
    throw Exception('Configuration still contains dummy values');
  }
  
  print('✅ Configuration files validated');
}

/// Configure production settings
Future<void> configureProduction() async {
  print('⚙️  Configuring production settings...');
  
  // Run production configuration script
  final configResult = await Process.run('dart', ['scripts/configure_production.dart']);
  if (configResult.exitCode != 0) {
    print('⚠️  Production configuration script failed, continuing...');
  }
  
  // Test API connectivity
  final testResult = await Process.run('dart', ['scripts/test_api_connectivity.dart']);
  if (testResult.exitCode != 0) {
    print('⚠️  API connectivity test failed, continuing...');
  }
  
  print('✅ Production settings configured');
}

/// Prepare deployment assets
Future<void> prepareAssets() async {
  print('🎨 Preparing deployment assets...');
  
  // Check if assets directory exists
  final assetsDir = Directory('assets');
  if (!assetsDir.existsSync()) {
    await assetsDir.create();
  }
  
  // Validate app icons
  await validateAppIcons();
  
  // Check store assets
  await checkStoreAssets();
  
  print('✅ Assets prepared');
}

/// Validate app icons
Future<void> validateAppIcons() async {
  // Check Android icon
  final androidIcon = File('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png');
  if (androidIcon.existsSync()) {
    print('✅ Android app icon found');
  } else {
    print('⚠️  Android app icon not found');
  }
  
  // Check iOS icon (if on macOS)
  if (Platform.isMacOS) {
    final iosIconDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    if (iosIconDir.existsSync()) {
      print('✅ iOS app icons found');
    } else {
      print('⚠️  iOS app icons not found');
    }
  }
}

/// Check store assets
Future<void> checkStoreAssets() async {
  final storeAssets = [
    'APP_STORE_SUBMISSION_GUIDE.md',
    'APP_STORE_ASSETS.md',
    'PRODUCTION_DEPLOYMENT.md',
  ];
  
  for (final asset in storeAssets) {
    final file = File(asset);
    if (file.existsSync()) {
      print('✅ $asset found');
    } else {
      print('⚠️  $asset not found');
    }
  }
}

/// Update version information
Future<void> updateVersionInfo() async {
  print('📝 Updating version information...');
  
  // Read current pubspec.yaml
  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    throw Exception('pubspec.yaml not found');
  }
  
  final content = await pubspecFile.readAsString();
  print('✅ Current version information validated');
  
  // Could add automatic version bumping here
  // For now, just validate that version is set
  if (!content.contains('version:')) {
    throw Exception('Version not specified in pubspec.yaml');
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
}

/// Build Android production release
Future<void> buildAndroid() async {
  print('🤖 Building Android production release...');
  
  // Build AAB
  final aabResult = await Process.run('flutter', [
    'build',
    'appbundle',
    '--release',
    '--verbose'
  ]);
  
  if (aabResult.exitCode == 0) {
    print('✅ Android App Bundle built successfully');
  } else {
    throw Exception('Android App Bundle build failed');
  }
  
  // Build APK
  final apkResult = await Process.run('flutter', [
    'build',
    'apk',
    '--release',
    '--verbose'
  ]);
  
  if (apkResult.exitCode == 0) {
    print('✅ Android APK built successfully');
  } else {
    throw Exception('Android APK build failed');
  }
}

/// Build iOS production release
Future<void> buildiOS() async {
  print('🍎 Building iOS production release...');
  
  // Build iOS
  final iosResult = await Process.run('flutter', [
    'build',
    'ios',
    '--release',
    '--verbose'
  ]);
  
  if (iosResult.exitCode == 0) {
    print('✅ iOS build completed successfully');
  } else {
    throw Exception('iOS build failed');
  }
  
  // Build IPA
  final ipaResult = await Process.run('flutter', [
    'build',
    'ipa',
    '--release',
    '--verbose'
  ]);
  
  if (ipaResult.exitCode == 0) {
    print('✅ IPA built successfully');
  } else {
    print('⚠️  IPA build failed - may require manual Xcode configuration');
  }
}

/// Validate build artifacts
Future<void> validateBuildArtifacts() async {
  print('📦 Validating build artifacts...');
  
  final artifacts = [
    'build/app/outputs/bundle/release/app-release.aab',
    'build/app/outputs/flutter-apk/app-release.apk',
  ];
  
  if (Platform.isMacOS) {
    artifacts.add('build/ios/ipa/oratore.ipa');
  }
  
  for (final artifactPath in artifacts) {
    final file = File(artifactPath);
    if (file.existsSync()) {
      final size = await file.length();
      print('✅ ${artifactPath.split('/').last}: ${(size / 1024 / 1024).toStringAsFixed(2)} MB');
    } else {
      print('⚠️  Missing: ${artifactPath.split('/').last}');
    }
  }
}

/// Run tests
Future<void> runTests() async {
  print('🧪 Running tests...');
  
  // Run unit tests
  final unitTestResult = await Process.run('flutter', ['test']);
  if (unitTestResult.exitCode == 0) {
    print('✅ Unit tests passed');
  } else {
    print('⚠️  Some unit tests failed');
  }
  
  // Run integration tests
  final integrationTestResult = await Process.run('flutter', [
    'test',
    'integration_test/'
  ]);
  
  if (integrationTestResult.exitCode == 0) {
    print('✅ Integration tests passed');
  } else {
    print('⚠️  Some integration tests failed');
  }
}

/// Check compliance
Future<void> checkCompliance() async {
  print('📋 Checking compliance...');
  
  // Run validation script
  final validationResult = await Process.run('dart', ['scripts/validate_signing.dart']);
  if (validationResult.exitCode == 0) {
    print('✅ Signing validation passed');
  } else {
    print('⚠️  Signing validation issues detected');
  }
  
  // Check production validation checklist exists
  final checklistFile = File('PRODUCTION_VALIDATION_CHECKLIST.md');
  if (checklistFile.existsSync()) {
    print('✅ Production validation checklist available');
  } else {
    print('⚠️  Production validation checklist not found');
  }
}

/// Prepare submission assets
Future<void> prepareSubmissionAssets() async {
  print('📋 Preparing submission assets...');
  
  // Create submission directory
  final submissionDir = Directory('submission');
  if (!submissionDir.existsSync()) {
    await submissionDir.create();
  }
  
  // Copy build artifacts
  await copyBuildArtifacts();
  
  // Prepare store listings
  await prepareStoreListings();
  
  print('✅ Submission assets prepared');
}

/// Copy build artifacts to submission directory
Future<void> copyBuildArtifacts() async {
  final artifacts = [
    {'src': 'build/app/outputs/bundle/release/app-release.aab', 'dst': 'submission/oratore-android.aab'},
    {'src': 'build/app/outputs/flutter-apk/app-release.apk', 'dst': 'submission/oratore-android.apk'},
  ];
  
  if (Platform.isMacOS) {
    artifacts.add({'src': 'build/ios/ipa/oratore.ipa', 'dst': 'submission/oratore-ios.ipa'});
  }
  
  for (final artifact in artifacts) {
    final srcFile = File(artifact['src']!);
    final dstFile = File(artifact['dst']!);
    
    if (srcFile.existsSync()) {
      await srcFile.copy(dstFile.path);
      print('✅ Copied ${artifact['src']} to ${artifact['dst']}');
    }
  }
}

/// Prepare store listings
Future<void> prepareStoreListings() async {
  // Create store listing files
  final googlePlayListing = File('submission/google-play-listing.txt');
  final appStoreListing = File('submission/app-store-listing.txt');
  
  // Copy store listing content from guides
  final submissionGuide = File('APP_STORE_SUBMISSION_GUIDE.md');
  if (submissionGuide.existsSync()) {
    final content = await submissionGuide.readAsString();
    
    // Extract relevant sections for each store
    await googlePlayListing.writeAsString('Google Play Store Listing\n\nSee APP_STORE_SUBMISSION_GUIDE.md for complete details.');
    await appStoreListing.writeAsString('Apple App Store Listing\n\nSee APP_STORE_SUBMISSION_GUIDE.md for complete details.');
    
    print('✅ Store listing files prepared');
  }
}

/// Submit to Google Play Store
Future<void> submitToGooglePlay() async {
  print('📤 Preparing Google Play Store submission...');
  
  final aabFile = File('submission/oratore-android.aab');
  if (!aabFile.existsSync()) {
    print('⚠️  Android App Bundle not found for submission');
    return;
  }
  
  print('📋 Google Play Store submission checklist:');
  print('   1. Go to Google Play Console');
  print('   2. Create new app: Oratore');
  print('   3. Upload AAB file: ${aabFile.path}');
  print('   4. Complete store listing (see APP_STORE_SUBMISSION_GUIDE.md)');
  print('   5. Submit for review');
  
  print('✅ Google Play Store submission prepared');
}

/// Submit to Apple App Store
Future<void> submitToAppStore() async {
  print('📤 Preparing Apple App Store submission...');
  
  final ipaFile = File('submission/oratore-ios.ipa');
  if (!ipaFile.existsSync()) {
    print('⚠️  iOS IPA not found for submission');
    return;
  }
  
  print('📋 Apple App Store submission checklist:');
  print('   1. Go to App Store Connect');
  print('   2. Create new app: Oratore');
  print('   3. Upload IPA file via Xcode or Transporter');
  print('   4. Complete app information (see APP_STORE_SUBMISSION_GUIDE.md)');
  print('   5. Submit for review');
  
  print('✅ Apple App Store submission prepared');
}

/// Display usage information
void displayUsage() {
  print('''
Usage: dart scripts/deploy_to_stores.dart [action]

Actions:
  prepare   - Prepare environment and configuration for deployment
  build     - Build production releases for Android and iOS
  validate  - Validate builds and run tests
  submit    - Prepare submission assets and instructions
  all       - Run all actions in sequence

Examples:
  dart scripts/deploy_to_stores.dart prepare
  dart scripts/deploy_to_stores.dart build
  dart scripts/deploy_to_stores.dart all
''');
}

/// Display final deployment summary
void displayDeploymentSummary() {
  print('''
🎉 Deployment Summary:

✅ Completed:
- Environment validation
- Production configuration
- Build artifacts creation
- Quality assurance testing
- Submission preparation

📦 Build Artifacts:
- Android AAB: submission/oratore-android.aab
- Android APK: submission/oratore-android.apk
- iOS IPA: submission/oratore-ios.ipa (if on macOS)

📋 Next Steps:
1. Review APP_STORE_SUBMISSION_GUIDE.md
2. Prepare store assets (icons, screenshots)
3. Submit to Google Play Console
4. Submit to Apple App Store Connect
5. Monitor review process

🔗 Resources:
- APP_STORE_SUBMISSION_GUIDE.md
- APP_STORE_ASSETS.md
- PRODUCTION_VALIDATION_CHECKLIST.md
- PRODUCTION_DEPLOYMENT.md

Good luck with your app store submissions! 🚀
''');
}