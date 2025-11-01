#!/usr/bin/env dart

import 'dart:io';

/// Script to set up iOS signing configuration
/// Usage: dart scripts/setup_ios_signing.dart
void main(List<String> args) async {
  print('🍎 Setting up iOS signing configuration...\n');

  try {
    // Check prerequisites
    await checkPrerequisites();
    
    // Verify Xcode project configuration
    await verifyXcodeConfiguration();
    
    // Check signing certificates
    await checkSigningCertificates();
    
    // Verify provisioning profiles
    await checkProvisioningProfiles();
    
    // Update Info.plist if needed
    await updateInfoPlist();
    
    print('\n✅ iOS signing setup completed successfully!');
    print('🚀 Ready to build iOS releases.');
    print('\n📝 Next steps:');
    print('   1. Open ios/Runner.xcworkspace in Xcode');
    print('   2. Select your development team in Signing & Capabilities');
    print('   3. Verify bundle identifier is com.oratore.app');
    print('   4. Test build with: flutter build ios --release');
    
  } catch (e) {
    print('\n❌ iOS signing setup failed: $e');
    exit(1);
  }
}

/// Check prerequisites for iOS development
Future<void> checkPrerequisites() async {
  print('🔍 Checking prerequisites...');
  
  // Check if running on macOS
  if (!Platform.isMacOS) {
    throw Exception('iOS development requires macOS');
  }
  
  // Check if Xcode is installed
  try {
    final result = await Process.run('xcode-select', ['--print-path']);
    if (result.exitCode == 0) {
      print('✅ Xcode found at: ${result.stdout.toString().trim()}');
    } else {
      throw Exception('Xcode not properly configured');
    }
  } catch (e) {
    throw Exception('Xcode not found. Please install Xcode from the App Store.');
  }
  
  // Check if Flutter iOS tools are available
  try {
    final result = await Process.run('flutter', ['doctor', '--verbose']);
    if (result.stdout.toString().contains('iOS toolchain')) {
      print('✅ Flutter iOS toolchain available');
    } else {
      print('⚠️  Flutter iOS toolchain may have issues. Run: flutter doctor');
    }
  } catch (e) {
    throw Exception('Flutter not found in PATH');
  }
}

/// Verify Xcode project configuration
Future<void> verifyXcodeConfiguration() async {
  print('📱 Verifying Xcode project configuration...');
  
  // Check if workspace exists
  final workspaceFile = File('ios/Runner.xcworkspace/contents.xcworkspacedata');
  if (!workspaceFile.existsSync()) {
    throw Exception('Xcode workspace not found. Run: flutter create . --platforms=ios');
  }
  
  // Check if Podfile exists and is configured
  final podfile = File('ios/Podfile');
  if (podfile.existsSync()) {
    final content = await podfile.readAsString();
    if (content.contains('platform :ios, \'12.0\'')) {
      print('✅ iOS deployment target set to 12.0');
    } else {
      print('⚠️  iOS deployment target may not be set correctly');
    }
  } else {
    throw Exception('Podfile not found');
  }
  
  print('✅ Xcode project configuration verified');
}

/// Check signing certificates
Future<void> checkSigningCertificates() async {
  print('🔐 Checking signing certificates...');
  
  try {
    // List available certificates
    final result = await Process.run('security', [
      'find-identity',
      '-v',
      '-p',
      'codesigning'
    ]);
    
    if (result.exitCode == 0) {
      final output = result.stdout.toString();
      
      // Check for development certificates
      if (output.contains('iPhone Developer') || output.contains('Apple Development')) {
        print('✅ Development certificate found');
      } else {
        print('⚠️  No development certificate found');
      }
      
      // Check for distribution certificates
      if (output.contains('iPhone Distribution') || output.contains('Apple Distribution')) {
        print('✅ Distribution certificate found');
      } else {
        print('⚠️  No distribution certificate found');
        print('   Create one at: https://developer.apple.com/account/resources/certificates/');
      }
      
    } else {
      print('⚠️  Could not check certificates');
    }
  } catch (e) {
    print('⚠️  Certificate check failed: $e');
  }
}

/// Check provisioning profiles
Future<void> checkProvisioningProfiles() async {
  print('📋 Checking provisioning profiles...');
  
  final profilesDir = Directory('${Platform.environment['HOME']}/Library/MobileDevice/Provisioning Profiles');
  
  if (profilesDir.existsSync()) {
    final profiles = profilesDir.listSync().where((f) => f.path.endsWith('.mobileprovision'));
    
    if (profiles.isNotEmpty) {
      print('✅ Found ${profiles.length} provisioning profile(s)');
      
      // Check for profiles matching our bundle ID
      bool foundMatchingProfile = false;
      for (final profile in profiles) {
        try {
          final result = await Process.run('security', [
            'cms',
            '-D',
            '-i',
            profile.path
          ]);
          
          if (result.exitCode == 0 && result.stdout.toString().contains('com.oratore.app')) {
            foundMatchingProfile = true;
            break;
          }
        } catch (e) {
          // Ignore individual profile parsing errors
        }
      }
      
      if (foundMatchingProfile) {
        print('✅ Found provisioning profile for com.oratore.app');
      } else {
        print('⚠️  No provisioning profile found for com.oratore.app');
        print('   Create one at: https://developer.apple.com/account/resources/profiles/');
      }
      
    } else {
      print('⚠️  No provisioning profiles found');
    }
  } else {
    print('⚠️  Provisioning profiles directory not found');
  }
}

/// Update Info.plist with required configurations
Future<void> updateInfoPlist() async {
  print('📄 Updating Info.plist...');
  
  final infoPlistFile = File('ios/Runner/Info.plist');
  if (!infoPlistFile.existsSync()) {
    throw Exception('Info.plist not found');
  }
  
  String content = await infoPlistFile.readAsString();
  bool modified = false;
  
  // Ensure microphone usage description is present
  if (!content.contains('NSMicrophoneUsageDescription')) {
    final microphoneDescription = '''
	<key>NSMicrophoneUsageDescription</key>
	<string>Oratore necesita acceso al micrófono para grabar tu voz durante las sesiones de práctica y proporcionar análisis de tu discurso.</string>''';
    
    content = content.replaceFirst(
      '</dict>',
      '$microphoneDescription\n</dict>'
    );
    modified = true;
    print('✅ Added microphone usage description');
  }
  
  // Ensure background audio mode is configured
  if (!content.contains('UIBackgroundModes')) {
    final backgroundModes = '''
	<key>UIBackgroundModes</key>
	<array>
		<string>audio</string>
	</array>''';
    
    content = content.replaceFirst(
      '</dict>',
      '$backgroundModes\n</dict>'
    );
    modified = true;
    print('✅ Added background audio mode');
  }
  
  // Update minimum iOS version if needed
  if (content.contains('<string>11.0</string>') && content.contains('MinimumOSVersion')) {
    content = content.replaceAll(
      '<string>11.0</string>',
      '<string>12.0</string>'
    );
    modified = true;
    print('✅ Updated minimum iOS version to 12.0');
  }
  
  if (modified) {
    await infoPlistFile.writeAsString(content);
    print('✅ Info.plist updated');
  } else {
    print('✅ Info.plist already configured');
  }
}

/// Display signing setup instructions
void displayInstructions() {
  print('''
📋 iOS Signing Setup Instructions:

1. **Open Xcode Project**:
   open ios/Runner.xcworkspace

2. **Configure Signing**:
   - Select Runner project in navigator
   - Go to "Signing & Capabilities" tab
   - Select your Apple Developer team
   - Verify Bundle Identifier: com.oratore.app

3. **Required Certificates** (create at developer.apple.com):
   - iOS Development Certificate (for testing)
   - iOS Distribution Certificate (for App Store)

4. **Required Provisioning Profiles**:
   - Development profile for com.oratore.app
   - Distribution profile for com.oratore.app

5. **Test Build**:
   flutter build ios --release

6. **Create Archive** (for App Store):
   - In Xcode: Product → Archive
   - Distribute App → App Store Connect
''');
}