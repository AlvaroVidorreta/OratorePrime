#!/usr/bin/env dart

import 'dart:io';

/// Script to generate Android keystore for production signing
/// Usage: dart scripts/generate_android_keystore.dart
void main(List<String> args) async {
  print('🔐 Generating Android keystore for production signing...\n');

  try {
    // Check if keytool is available
    await checkKeytoolAvailable();
    
    // Create keystore directory
    await createKeystoreDirectory();
    
    // Generate keystore
    await generateKeystore();
    
    // Create key.properties file
    await createKeyPropertiesFile();
    
    print('\n✅ Android keystore generation completed successfully!');
    print('📱 Ready to build signed Android releases.');
    print('\n⚠️  IMPORTANT: Keep your keystore and passwords secure!');
    print('   - Back up the keystore file');
    print('   - Store passwords in a secure location');
    print('   - Never commit key.properties to version control');
    
  } catch (e) {
    print('\n❌ Keystore generation failed: $e');
    exit(1);
  }
}

/// Check if keytool is available in PATH
Future<void> checkKeytoolAvailable() async {
  print('🔍 Checking for keytool...');
  
  try {
    final result = await Process.run('keytool', ['-help']);
    if (result.exitCode == 0) {
      print('✅ keytool found');
    } else {
      throw Exception('keytool not working properly');
    }
  } catch (e) {
    throw Exception(
      'keytool not found. Please install Java JDK and ensure keytool is in your PATH.'
    );
  }
}

/// Create keystore directory if it doesn't exist
Future<void> createKeystoreDirectory() async {
  print('📁 Creating keystore directory...');
  
  final keystoreDir = Directory('android/app/keystore');
  if (!keystoreDir.existsSync()) {
    await keystoreDir.create(recursive: true);
    print('✅ Keystore directory created');
  } else {
    print('✅ Keystore directory already exists');
  }
}

/// Generate the keystore file
Future<void> generateKeystore() async {
  print('🔑 Generating keystore...');
  
  final keystoreFile = File('android/app/keystore/release.keystore');
  if (keystoreFile.existsSync()) {
    print('⚠️  Keystore already exists. Skipping generation.');
    return;
  }
  
  // Get keystore information from user
  final keystoreInfo = await getKeystoreInfo();
  
  // Generate keystore using keytool
  final args = [
    '-genkey',
    '-v',
    '-keystore', 'android/app/keystore/release.keystore',
    '-alias', 'oratore-release',
    '-keyalg', 'RSA',
    '-keysize', '2048',
    '-validity', '10000',
    '-storepass', keystoreInfo['storePassword']!,
    '-keypass', keystoreInfo['keyPassword']!,
    '-dname', 'CN=${keystoreInfo['commonName']}, OU=${keystoreInfo['organizationUnit']}, O=${keystoreInfo['organization']}, L=${keystoreInfo['locality']}, ST=${keystoreInfo['state']}, C=${keystoreInfo['country']}',
  ];
  
  final result = await Process.run('keytool', args);
  
  if (result.exitCode == 0) {
    print('✅ Keystore generated successfully');
  } else {
    throw Exception('Failed to generate keystore: ${result.stderr}');
  }
}

/// Get keystore information from user
Future<Map<String, String>> getKeystoreInfo() async {
  print('\n📝 Please provide keystore information:');
  
  final info = <String, String>{};
  
  // Get passwords
  info['storePassword'] = await getPassword('Enter keystore password (min 6 characters): ');
  info['keyPassword'] = await getPassword('Enter key password (min 6 characters): ');
  
  // Get certificate information
  stdout.write('Enter your name (CN): ');
  info['commonName'] = stdin.readLineSync() ?? 'Oratore Developer';
  
  stdout.write('Enter organizational unit (OU) [default: Development]: ');
  info['organizationUnit'] = stdin.readLineSync()?.isNotEmpty == true 
      ? stdin.readLineSync()! 
      : 'Development';
  
  stdout.write('Enter organization (O) [default: Oratore]: ');
  info['organization'] = stdin.readLineSync()?.isNotEmpty == true 
      ? stdin.readLineSync()! 
      : 'Oratore';
  
  stdout.write('Enter city/locality (L) [default: Unknown]: ');
  info['locality'] = stdin.readLineSync()?.isNotEmpty == true 
      ? stdin.readLineSync()! 
      : 'Unknown';
  
  stdout.write('Enter state/province (ST) [default: Unknown]: ');
  info['state'] = stdin.readLineSync()?.isNotEmpty == true 
      ? stdin.readLineSync()! 
      : 'Unknown';
  
  stdout.write('Enter country code (C) [default: US]: ');
  info['country'] = stdin.readLineSync()?.isNotEmpty == true 
      ? stdin.readLineSync()! 
      : 'US';
  
  return info;
}

/// Get password with validation
Future<String> getPassword(String prompt) async {
  while (true) {
    stdout.write(prompt);
    final password = stdin.readLineSync();
    
    if (password == null || password.length < 6) {
      print('❌ Password must be at least 6 characters long');
      continue;
    }
    
    return password;
  }
}

/// Create key.properties file
Future<void> createKeyPropertiesFile() async {
  print('📄 Creating key.properties file...');
  
  final keyPropertiesFile = File('android/key.properties');
  if (keyPropertiesFile.existsSync()) {
    print('⚠️  key.properties already exists. Skipping creation.');
    return;
  }
  
  // Get passwords again for key.properties
  print('\n🔐 Enter the same passwords for key.properties:');
  final storePassword = await getPassword('Keystore password: ');
  final keyPassword = await getPassword('Key password: ');
  
  final content = '''# Android Signing Configuration
# Generated by generate_android_keystore.dart
# DO NOT commit this file to version control

storePassword=$storePassword
keyPassword=$keyPassword
keyAlias=oratore-release
storeFile=keystore/release.keystore
''';
  
  await keyPropertiesFile.writeAsString(content);
  print('✅ key.properties file created');
  
  // Add to .gitignore if not already there
  await addToGitignore();
}

/// Add key.properties to .gitignore
Future<void> addToGitignore() async {
  final gitignoreFile = File('android/.gitignore');
  
  if (gitignoreFile.existsSync()) {
    final content = await gitignoreFile.readAsString();
    if (!content.contains('key.properties')) {
      await gitignoreFile.writeAsString('$content\nkey.properties\n');
      print('✅ Added key.properties to .gitignore');
    }
  } else {
    await gitignoreFile.writeAsString('key.properties\n');
    print('✅ Created .gitignore with key.properties');
  }
}